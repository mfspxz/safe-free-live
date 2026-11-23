#!/usr/bin/env bash
# restore-from-snapshot.sh — restore a snapshot into a target root.
#
# Usage: restore-from-snapshot.sh <snapshot-dir> <target-root>
#
# Created at task 099 (the 099 test needs it) ahead of task 102,
# which owns the restore tooling. Task 102 re-verifies it.
#
# Semantics (deliberately conservative):
#   - Copies every file from the snapshot OVER the target root.
#     Files the snapshot contains are restored byte-identical.
#   - Files in the target that are NOT in the snapshot are LEFT
#     ALONE. A restore never deletes — deleting is safe-free's
#     job, behind its own gates, never a side effect of restore.
#   - The snapshot dir must live under ~/workspace/snapshots/
#     (no restoring from arbitrary paths).
#   - After the copy, every snapshot file's sha256 is compared
#     against its restored copy. Any mismatch -> exit 1, and NO
#     ledger entry is written (a failed restore is not a restore).
#   - On success, appends a RESTORE entry to the ledger via
#     append_ledger.py (path = target root, reason names the
#     snapshot).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
APPEND_LEDGER="$REPO_ROOT/safe-free/ledger/append_ledger.py"
LEDGER_FILE="${HOME}/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl"
SNAPSHOT_BASE="${HOME}/workspace/snapshots"

SNAPSHOT="${1:-}"
TARGET="${2:-}"
[[ -n "$SNAPSHOT" && -n "$TARGET" ]] || { echo "usage: restore-from-snapshot.sh <snapshot-dir> <target-root>" >&2; exit 1; }

# Canonicalize both paths (no symlinks, no ..).
SNAPSHOT="$(realpath "$SNAPSHOT" 2>/dev/null)" || { echo "DENY: snapshot dir does not exist: $1" >&2; exit 1; }
TARGET="$(realpath "$TARGET" 2>/dev/null)" || { echo "DENY: target root does not exist: $2" >&2; exit 1; }

case "$SNAPSHOT" in
    "$SNAPSHOT_BASE"/*) ;;
    *) echo "DENY: snapshot must live under $SNAPSHOT_BASE" >&2; exit 1 ;;
esac
[[ -d "$SNAPSHOT" ]] || { echo "DENY: not a directory: $SNAPSHOT" >&2; exit 1; }
[[ -d "$TARGET" ]] || { echo "DENY: not a directory: $TARGET" >&2; exit 1; }

# Copy snapshot contents over the target (never deletes).
cp -a "$SNAPSHOT/." "$TARGET/"

# Verify: every snapshot file must match its restored copy.
python3 - "$SNAPSHOT" "$TARGET" <<'PYEOF'
import hashlib, os, sys
snap, target = sys.argv[1], sys.argv[2]
def sha(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for chunk in iter(lambda: f.read(65536), b''):
            h.update(chunk)
    return h.hexdigest()
bad = []
count = 0
for root, _dirs, files in os.walk(snap):
    for name in files:
        src = os.path.join(root, name)
        rel = os.path.relpath(src, snap)
        dst = os.path.join(target, rel)
        count += 1
        if not os.path.isfile(dst):
            bad.append(f"{rel}: missing after restore")
        elif sha(src) != sha(dst):
            bad.append(f"{rel}: hash mismatch after restore")
if bad:
    print("RESTORE-VERIFY FAILED:", file=sys.stderr)
    for b in bad:
        print(f"  {b}", file=sys.stderr)
    sys.exit(1)
print(f"RESTORE-VERIFIED: {count} file(s) match snapshot")
PYEOF

python3 "$APPEND_LEDGER" "$LEDGER_FILE" RESTORE "$TARGET" \
    --reason "restored from snapshot $(basename "$SNAPSHOT")"
echo "restored $SNAPSHOT -> $TARGET"
