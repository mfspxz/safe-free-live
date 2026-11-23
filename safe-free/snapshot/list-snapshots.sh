#!/usr/bin/env bash
set -euo pipefail

# list-snapshots.sh: Lists snapshots in the snapshot directory
# Sorted by newest first, showing date and size.

SNAPSHOT_ROOT="${HOME}/workspace/snapshots"

if [[ ! -d "${SNAPSHOT_ROOT}" ]]; then
    echo "Snapshot directory ${SNAPSHOT_ROOT} does not exist."
    exit 0
fi

echo "Listing snapshots in ${SNAPSHOT_ROOT} (Newest First):"
echo "--------------------------------------------------------------------------------"
printf "%-30s %-20s %-10s\n" "SNAPSHOT_NAME" "DATE" "SIZE"
echo "--------------------------------------------------------------------------------"

# List safe-free-* dirs sorted newest-first by NAME (the name
# embeds the timestamp, which sorts lexicographically). Do NOT
# sort by mtime: cp -a preserves the source dir's mtime, so
# mtimes lie (the prune script documents the same rule).
# Sizes come from du; the date column is parsed from the name.
ls -d "${SNAPSHOT_ROOT}"/safe-free-*/ 2>/dev/null | sort -r | \
while read -r path; do
    path="${path%/}"
    name=$(basename "${path}")
    # Name form: safe-free-YYYYMMDD_HHMMSS-<window-id>
    ts="${name#safe-free-}"
    ts="${ts%%-*}"
    date_str="$(date -d "${ts:0:8} ${ts:9:2}:${ts:11:2}:${ts:13:2}" "+%Y-%m-%d %H:%M:%S" 2>/dev/null || echo "unknown")"
    size_str=$(du -sh "${path}" | cut -f1)
    printf "%-30s %-20s %-10s\n" "${name}" "${date_str}" "${size_str}"
done
