#!/usr/bin/env bash
set -euo pipefail

# snapshot.sh — copy a root to ~/workspace/snapshots/ and ledger it.
# Created at task 089 for the ledger wiring; the real snapshot
# mechanics (verify-readable, prune, restore) land at tasks 096+.
#
# Usage: snapshot.sh --window-id <id> [--root <path>]
# Snapshot name: safe-free-<ts>-<window-id> (Spec E — the wrapper's
# snapshot gate only recognises safe-free-* dirs).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
APPEND_LEDGER="$REPO_ROOT/safe-free/ledger/append_ledger.py"

# Default root if not provided
DEFAULT_ROOT="${HOME}/workspace/organelle/factory/shared-target"
LEDGER_FILE="${HOME}/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl"

usage() {
    echo "Usage: $0 --window-id <id> [--root <path>]"
    exit 1
}

# Parse arguments
WINDOW_ID=""
ROOT_PATH="$DEFAULT_ROOT"

while [[ $# -gt 0 ]]; do
    case $1 in
        --window-id) WINDOW_ID="$2"; shift 2 ;;
        --root) ROOT_PATH="$2"; shift 2 ;;
        *) usage ;;
    esac
done

if [[ -z "$WINDOW_ID" ]]; then
    usage
fi

# Ensure paths are set
ROOT_PATH="${ROOT_PATH:?ROOT_PATH must be set}"
LEDGER_FILE="${LEDGER_FILE:?LEDGER_FILE must be set}"

# Canonicalize the root: the metadata sidecar records it, and the
# wrapper matches it against canonicalized paths — a relative root
# would never match (proven at task 100: --root driver/logs/test-tmp
# recorded literally and the same-root check DENY'd a covered path).
ROOT_PATH="$(realpath "$ROOT_PATH" 2>/dev/null)" || { echo "DENY: root does not exist: $ROOT_PATH" >&2; exit 1; }

SNAPSHOT_BASE="${HOME}/workspace/snapshots"
# One timestamp for the dir name AND the metadata sidecar, so the
# wrapper can pair them (task 100).
TS="$(date +%Y%m%d_%H%M%S)"
SNAPSHOT_PATH="${SNAPSHOT_BASE}/safe-free-${TS}-${WINDOW_ID}"
META_PATH="${SNAPSHOT_BASE}/safe-free-${TS}-${WINDOW_ID}.meta.json"

mkdir -p "$SNAPSHOT_BASE"

# Determine FS and perform snapshot
if btrfs filesystem show "$ROOT_PATH" >/dev/null 2>&1; then
    FS_TYPE="btrfs"
    # Btrfs read-only snapshot
    btrfs subvolume snapshot -r "$ROOT_PATH" "$SNAPSHOT_PATH"
elif zfs list "$ROOT_PATH" >/dev/null 2>&1; then
    FS_TYPE="zfs"
    # ZFS snapshot logic: ZFS snapshots are not directories in the same way,
    # but for the purpose of this interface and the shared-target root,
    # we execute the zfs snapshot command.
    # Note: $ROOT_PATH for ZFS must be the dataset name.
    zfs snapshot "$ROOT_PATH@safe-free-${WINDOW_ID}"
    # For the driver/wrapper to have a path to track, we record the snapshot name
    SNAPSHOT_PATH="${ROOT_PATH}@safe-free-${WINDOW_ID}"
else
    FS_TYPE="cp-a"
    echo "NO CoW FS — using cp -a"
    if [[ "$SNAPSHOT_PATH" == "$ROOT_PATH"/* ]]; then
        # The destination lives INSIDE the root being snapshotted
        # (e.g. snapshotting ~/workspace/snapshots/ itself, which
        # the prune path needs). cp -a refuses to copy a dir into
        # itself ("cannot copy a directory ... into itself"), so
        # use tar with the destination excluded. Found at task 104:
        # the prune-test snapshot failed this way twice.
        echo "Snapshot destination is inside the root — using tar with the destination excluded"
        mkdir -p "$SNAPSHOT_PATH"
        dest_rel="${SNAPSHOT_PATH#$ROOT_PATH/}"
        tar cf - --exclude="./$dest_rel" -C "$ROOT_PATH" . | tar xf - -C "$SNAPSHOT_PATH"
    else
        cp -a "$ROOT_PATH" "$SNAPSHOT_PATH"
    fi
fi

# Verification: Snapshot must exist and be readable
# For ZFS, we check if the snapshot exists via zfs list
if [[ "$FS_TYPE" == "zfs" ]]; then
    if ! zfs list "$SNAPSHOT_PATH" >/dev/null 2>&1; then
        echo "ERROR: ZFS Snapshot $SNAPSHOT_PATH was not created." >&2
        exit 1
    fi
else
    if [[ ! -d "$SNAPSHOT_PATH" ]]; then
        echo "ERROR: Snapshot directory $SNAPSHOT_PATH was not created." >&2
        exit 1
    fi
    if [[ ! -r "$SNAPSHOT_PATH" ]]; then
        echo "ERROR: Snapshot $SNAPSHOT_PATH is not readable." >&2
        exit 1
    fi
fi

# Write the metadata sidecar (task 100): the wrapper's same-root
# snapshot check reads `root` from here. The sidecar lives next to
# the snapshot (not inside it — a btrfs read-only snapshot cannot
# be written into, and a zfs snapshot is not a directory at all).
python3 - "$META_PATH" "$SNAPSHOT_PATH" "$ROOT_PATH" "$WINDOW_ID" "$FS_TYPE" <<'PYEOF'
import json, sys
from datetime import datetime, timezone
meta_path, snap_path, root, window_id, fs_type = sys.argv[1:6]
meta = {
    "snapshot_path": snap_path,
    "root": root,
    "window_id": window_id,
    "created_at": datetime.now(timezone.utc).isoformat().replace("+00:00", "Z"),
    "fs_type": fs_type
}
with open(meta_path, 'w') as f:
    json.dump(meta, f, indent=2)
PYEOF

# Wire to ledger: Append SNAPSHOT entry (absolute tool path — the
# script must work from any CWD, not only the repo root). The
# reason names the root; --window-id carries the window. NO
# --quarantine-id: that field belongs on QUARANTINE/HARD_DELETE
# entries only (the 101 rewrite put the window id there and
# dropped --window-id — seq 25-27 carry that defect; the entries
# stand, the form is fixed from here on).
python3 "$APPEND_LEDGER" \
    "$LEDGER_FILE" \
    "SNAPSHOT" \
    "$SNAPSHOT_PATH" \
    --reason "Snapshot window $WINDOW_ID root $ROOT_PATH" \
    --window-id "$WINDOW_ID"

echo "Snapshot created: $SNAPSHOT_PATH"
echo "FS: $FS_TYPE"
