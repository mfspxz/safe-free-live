#!/bin/bash
# chattr-unprotect.sh: Removes filesystem protection attributes
# (-i from the live bench dirs and the spare list, -a from the
# ledger) to allow authorized modification or movement to
# quarantine. Requires root privileges.
#
# Usage: chattr-unprotect.sh --window-id <id> [path ...]
#   --window-id <id>: Required. The ID of the signed build window.
#   No paths: unprotect the standard set — every live_bench
#   entry from SPARE_LIST.json, plus the spare list itself and
#   the ledger.
#   Arguments: unprotect exactly those paths instead (-i, except
#   the ledger path itself, which gets -a).
#
# SAFETY: unprotect ONLY immediately before a safe-free operation
# that needs the path writable (e.g. quarantining a bench dir),
# and re-protect immediately after. An unprotected spare list or
# ledger is a window, not a state.
#
# Every -i/-a is logged to DELETE_LEDGER.jsonl with action
# CHATTR_UNPROTECT. A chattr failure or a ledger failure HALTs
# the script (exit 1).
#
# STATUS (2026-11-20, task 086): chattr is UNSUPPORTED on this
# VM's filesystem ("Operation not permitted"). This script is
# correct for a filesystem that supports chattr; here it fails
# loudly at the first chattr call.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
APPEND_LEDGER="$REPO_ROOT/safe-free/ledger/append_ledger.py"
SHARED_TARGET="/home/hatch/workspace/organelle/factory/shared-target"
SPARE_LIST="$SHARED_TARGET/SPARE_LIST.json"
LEDGER="$SHARED_TARGET/DELETE_LEDGER.jsonl"

if [[ $EUID -ne 0 ]]; then
    echo "This script must be run as root" >&2
    exit 1
fi

# Parse arguments: --window-id <id> is required (task 108: no
# unprotect without a window), the rest are paths. Single parse
# pass — the 108 executor left a doubled parse with
# thinking-out-loud comments; cleaned at the 096-112 gate.
WINDOW_ID=""
TARGET_PATHS=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --window-id)
            WINDOW_ID="${2:?--window-id requires a value}"
            shift 2
            ;;
        *)
            TARGET_PATHS+=("$1")
            shift 1
            ;;
    esac
done

if [[ -z "$WINDOW_ID" ]]; then
    echo "ERROR: --window-id <id> is required for unprotection." >&2
    echo "Usage: $0 --window-id <id> [path ...]" >&2
    exit 1
fi

log_unprotect() {
    local path="$1" attr="$2"
    if ! python3 "$APPEND_LEDGER" "$LEDGER" "CHATTR_UNPROTECT" "$path" \
        --reason "Removed chattr $attr via chattr-unprotect.sh" \
        --window-id "$WINDOW_ID"; then
        echo "HALT: chattr $attr removed from $path but the ledger append FAILED." >&2
        echo "HALT: The unprotection is unlogged — GAP_DECLARE this before proceeding." >&2
        exit 1
    fi
}

unprotect_one() {
    local path="$1"
    if [[ ! -e "$path" ]]; then
        echo "Skipping missing path: $path"
        return 0
    fi
    if [[ "$path" == "$LEDGER" ]]; then
        chattr -a "$path" || { echo "ERROR: chattr -a failed on $path (chattr unsupported on this filesystem?)" >&2; exit 1; }
        log_unprotect "$path" "-a"
    else
        chattr -i "$path" || { echo "ERROR: chattr -i failed on $path (chattr unsupported on this filesystem?)" >&2; exit 1; }
        log_unprotect "$path" "-i"
    fi
}

if [[ ${#TARGET_PATHS[@]} -gt 0 ]]; then
    for p in "${TARGET_PATHS[@]}"; do
        unprotect_one "$p"
    done
else
    mapfile -t benches < <(python3 -c "
import json
d = json.load(open('$SPARE_LIST'))
for e in d['entries']:
    if e.get('kind') == 'live_bench':
        print(e['path'])
")
    for b in "${benches[@]}"; do
        unprotect_one "$b"
    done
    unprotect_one "$SPARE_LIST"
    unprotect_one "$LEDGER"
fi

echo "Protection removed successfully for window $WINDOW_ID."
