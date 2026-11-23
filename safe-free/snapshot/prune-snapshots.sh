#!/usr/bin/env bash
# prune-snapshots.sh — keep the last 7 snapshots; older ones go
# through the safe-free hard-delete path (quarantine first, TTL,
# then hard-delete). Nothing is ever deleted directly by this
# script: the wrapper is the only deleter.
#
# Usage: prune-snapshots.sh [--dry-run]
#
# How it works:
#   - Snapshots are the safe-free-*/ dirs in $SNAPSHOT_ROOT,
#     sorted newest-first by NAME (the name embeds the timestamp,
#     which sorts lexicographically — mtimes lie, because cp -a
#     preserves the source dir's mtime).
#   - The 7 newest are kept. Each older one is quarantined via
#     the safe-free wrapper (--quarantine --confirm), which does
#     the move + the ledger entry + enforces the snapshot gate
#     (a snapshot covering the snapshots dir must exist — if the
#     gate DENYs, the prune stops, fail-closed).
#   - Before quarantining a snapshot, its .meta.json sidecar (if
#     any) is moved INSIDE the snapshot dir, so the metadata
#     travels with the snapshot into quarantine instead of being
#     orphaned in the snapshots dir. No metadata is deleted.
#   - The quarantined snapshots are hard-deleted later by the
#     normal TTL path (--hard-delete --from-quarantine), not by
#     this script.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SAFE_FREE="$REPO_ROOT/safe-free/wrapper/safe-free"
SNAPSHOT_ROOT="${SNAPSHOT_ROOT:-/home/hatch/workspace/snapshots}"
KEEP_COUNT=7

usage() {
    echo "Usage: $0 [--dry-run]"
    echo "Keeps the $KEEP_COUNT most recent snapshots in $SNAPSHOT_ROOT."
    echo "Older snapshots are quarantined via the safe-free wrapper."
    exit 1
}

DRY_RUN=0
if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=1
    echo "--- DRY RUN MODE: No files will be moved or deleted ---"
elif [[ -n "${1:-}" ]]; then
    usage
fi

if [[ ! -d "$SNAPSHOT_ROOT" ]]; then
    echo "Error: Snapshot root $SNAPSHOT_ROOT does not exist."
    exit 1
fi

# Snapshots sorted newest-first by name (name embeds the timestamp).
mapfile -t snapshots < <(ls -d "$SNAPSHOT_ROOT"/safe-free-*/ 2>/dev/null | sort -r)

if [[ ${#snapshots[@]} -le $KEEP_COUNT ]]; then
    echo "Found ${#snapshots[@]} snapshots. Nothing to prune (keep limit: $KEEP_COUNT)."
    exit 0
fi

echo "Found ${#snapshots[@]} snapshots. Keeping the $KEEP_COUNT most recent."

for (( i=$KEEP_COUNT; i<${#snapshots[@]}; i++ )); do
    snap_path="${snapshots[$i]%/}"   # strip trailing slash
    snap_name="$(basename "$snap_path")"
    echo "Pruning: $snap_path"
    if [[ $DRY_RUN -eq 1 ]]; then
        echo "[DRY-RUN] Would quarantine $snap_path via the safe-free wrapper"
        continue
    fi
    # Move the metadata sidecar inside the snapshot dir first, so
    # it travels with the snapshot into quarantine.
    sidecar="${SNAPSHOT_ROOT}/${snap_name}.meta.json"
    if [[ -f "$sidecar" ]]; then
        mv "$sidecar" "$snap_path/"
        echo "  (moved sidecar ${snap_name}.meta.json inside)"
    fi
    # The wrapper does the move + ledger entry + gates. A DENY
    # stops the prune — fail-closed, do not continue past a gate.
    if ! bash "$SAFE_FREE" --quarantine --confirm "$snap_path"; then
        echo "Error: safe-free wrapper refused to quarantine $snap_path — prune stopped." >&2
        exit 1
    fi
done

echo "Pruning complete."
