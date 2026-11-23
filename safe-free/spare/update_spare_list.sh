#!/usr/bin/env bash
# update_spare_list.sh — the ONLY way to change the spare list.
# Every change is verified, signed, and ledgered, or it does not happen.
#
# Usage:
#   update_spare_list.sh add <entry-json-file> [--reason R]
#   update_spare_list.sh remove <path> [--reason R]
#   update_spare_list.sh upgrade <schema-version> [--reason R]
#
# Steps, in order (fail-closed; any failure restores the backup):
#   1. verify the current list (verify_spare_list.py must ALLOW)
#   2. back up list + sha + sig
#   3. apply the change (python3; add refuses duplicate paths,
#      remove refuses unknown paths, upgrade needs an integer)
#   4. recompute sha256 + re-sign with pl wsign
#   5. verify the NEW list (must ALLOW)
#   6. append the ledger entry via append_ledger.py
#      (SPARE_LIST_ADD / SPARE_LIST_REMOVE / SPARE_LIST_UPGRADE_V2;
#      path = the entry's path for add/remove, the list itself for
#      upgrade)
#
# Env overrides (for testing against a copied root — the ledger
# follows the root, so a test root never touches the live ledger):
#   SAFE_FREE_SHARED_TARGET (default ~/workspace/organelle/factory/shared-target)
#   PL (default ~/workspace/proof-ledger/pl)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SHARED_TARGET="${SAFE_FREE_SHARED_TARGET:-$HOME/workspace/organelle/factory/shared-target}"
SPARE_LIST_JSON="$SHARED_TARGET/SPARE_LIST.json"
SPARE_LIST_SHA="$SHARED_TARGET/SPARE_LIST.json.sha256"
SPARE_LIST_SIG="$SHARED_TARGET/SPARE_LIST.json.sig"
LEDGER_FILE="$SHARED_TARGET/DELETE_LEDGER.jsonl"
PL="${PL:-$HOME/workspace/proof-ledger/pl}"

ACTION="${1:-}"
TARGET="${2:-}"
REASON="spare-list $ACTION via update_spare_list.sh"
if [[ "${3:-}" == "--reason" && -n "${4:-}" ]]; then
    REASON="$4"
fi

case "$ACTION" in
    add|remove|upgrade) ;;
    *) echo "DENY: usage: update_spare_list.sh <add|remove|upgrade> <target> [--reason R]" >&2; exit 1 ;;
esac
[[ -n "$TARGET" ]] || { echo "DENY: target required" >&2; exit 1; }

VERIFY=(python3 "$REPO_ROOT/safe-free/spare/verify_spare_list.py" "$SPARE_LIST_JSON" "$SPARE_LIST_SHA" "$SPARE_LIST_SIG")

# 1. The current list must verify before anything changes.
"${VERIFY[@]}" >/dev/null || { echo "DENY: current spare list does not verify — refusing to change it" >&2; exit 1; }

# 2. Back up list + sha + sig; restore on any later failure.
BACKUP_DIR="$(mktemp -d)"
cp "$SPARE_LIST_JSON" "$SPARE_LIST_SHA" "$SPARE_LIST_SIG" "$BACKUP_DIR/"
restore() {
    cp "$BACKUP_DIR/SPARE_LIST.json" "$BACKUP_DIR/SPARE_LIST.json.sha256" "$BACKUP_DIR/SPARE_LIST.json.sig" "$SHARED_TARGET/"
    echo "restored spare list from backup" >&2
}
trap 'restore' ERR

# 3. Apply the change.
case "$ACTION" in
    add)
        [[ -f "$TARGET" ]] || { echo "DENY: entry file not found: $TARGET" >&2; exit 1; }
        ENTRY_PATH="$(python3 - "$SPARE_LIST_JSON" "$TARGET" <<'PYEOF'
import json, sys
from datetime import datetime, timezone
list_path, entry_path = sys.argv[1], sys.argv[2]
d = json.load(open(list_path))
entry = json.load(open(entry_path))
required = {"path", "kind", "protection", "rebuild_cost_min", "rebuild_cost_class",
            "rebuild_cmd", "rebuild_inputs_hash", "output_hash", "owner", "notes"}
missing = required - set(entry)
if missing:
    print(f"DENY: entry is missing fields: {sorted(missing)}", file=sys.stderr)
    sys.exit(1)
if any(e.get("path") == entry["path"] for e in d["entries"]):
    print(f"DENY: an entry already exists for {entry['path']}", file=sys.stderr)
    sys.exit(1)
d["entries"].append(entry)
d["updated_at"] = datetime.now(timezone.utc).isoformat().replace("+00:00", "Z")
import os
d["updated_by"] = os.environ.get("USER", "unknown")
json.dump(d, open(list_path, "w"), indent=2)
print(entry["path"])
PYEOF
)"
        LEDGER_ACTION="SPARE_LIST_ADD"
        LEDGER_PATH="$ENTRY_PATH"
        ;;
    remove)
        python3 - "$SPARE_LIST_JSON" "$TARGET" <<'PYEOF'
import json, sys
from datetime import datetime, timezone
import os
list_path, target = sys.argv[1], sys.argv[2]
d = json.load(open(list_path))
before = len(d["entries"])
d["entries"] = [e for e in d["entries"] if e.get("path") != target]
if len(d["entries"]) == before:
    print(f"DENY: no entry exists for {target}", file=sys.stderr)
    sys.exit(1)
d["updated_at"] = datetime.now(timezone.utc).isoformat().replace("+00:00", "Z")
d["updated_by"] = os.environ.get("USER", "unknown")
json.dump(d, open(list_path, "w"), indent=2)
PYEOF
        LEDGER_ACTION="SPARE_LIST_REMOVE"
        LEDGER_PATH="$TARGET"
        ;;
    upgrade)
        python3 - "$SPARE_LIST_JSON" "$TARGET" <<'PYEOF'
import json, sys
from datetime import datetime, timezone
import os
list_path, version = sys.argv[1], sys.argv[2]
try:
    version = int(version)
except ValueError:
    print(f"DENY: schema version must be an integer, got {version!r}", file=sys.stderr)
    sys.exit(1)
d = json.load(open(list_path))
d["schema_version"] = version
d["updated_at"] = datetime.now(timezone.utc).isoformat().replace("+00:00", "Z")
d["updated_by"] = os.environ.get("USER", "unknown")
json.dump(d, open(list_path, "w"), indent=2)
PYEOF
        LEDGER_ACTION="SPARE_LIST_UPGRADE_V2"
        LEDGER_PATH="$SPARE_LIST_JSON"
        ;;
esac

# 4. Recompute sha + re-sign.
(cd "$SHARED_TARGET" && sha256sum SPARE_LIST.json > SPARE_LIST.json.sha256)
"$PL" wsign op=sign file="$SPARE_LIST_JSON" desc="spare-list $ACTION $LEDGER_PATH" >/dev/null

# 5. The new list must verify.
"${VERIFY[@]}" >/dev/null || { echo "DENY: changed spare list does not verify — restoring backup" >&2; exit 1; }

# 6. Ledger the change. A ledger failure restores the list too —
# no spare change without a ledger entry.
python3 "$REPO_ROOT/safe-free/ledger/append_ledger.py" "$LEDGER_FILE" "$LEDGER_ACTION" "$LEDGER_PATH" --reason "$REASON"

trap - ERR
# Clean up the backup dir WITHOUT the recursive-force remove: the
# ban list (task 051) forbids that call outside the safe-free
# wrapper. These are copies in /tmp, not programme state — plain
# removal of the three known files + rmdir is the tidy path; a
# failure here is harmless (/tmp is scratch).
rm -f "$BACKUP_DIR/SPARE_LIST.json" "$BACKUP_DIR/SPARE_LIST.json.sha256" "$BACKUP_DIR/SPARE_LIST.json.sig" 2>/dev/null || true
rmdir "$BACKUP_DIR" 2>/dev/null || true
echo "OK: spare-list $ACTION ledgered as $LEDGER_ACTION"
