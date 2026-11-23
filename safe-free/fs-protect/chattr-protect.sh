#!/bin/bash
# chattr-protect.sh: Sets filesystem protection attributes on the
# live bench dirs (+i), the spare list (+i), and the ledger (+a).
# Requires root privileges.
#
# Usage: chattr-protect.sh [path ...]
#   No arguments: protect the standard set — every live_bench
#   entry from SPARE_LIST.json, plus the spare list itself and
#   the ledger.
#   Arguments: protect exactly those paths instead (+i, except
#   the ledger path itself, which always gets +a).
#
# +i vs +a (the difference the task names):
#   +i (immutable) blocks ALL writes: the file cannot be modified,
#   deleted, renamed, or linked to, even by root, until -i.
#   +a (append-only) allows appending to the end of the file but
#   forbids overwriting, truncating, or deleting existing data.
#   The ledger MUST be +a, never +i — an immutable ledger could
#   never take another entry, which would brick safe-free.
#
# Every +i/+a is logged to DELETE_LEDGER.jsonl with action
# CHATTR_PROTECT. A chattr failure or a ledger failure HALTs the
# script (exit 1) — a protection applied but unlogged is a gap,
# and a protection claimed but not applied is a lie.
#
# STATUS (2026-11-20, task 086): chattr is UNSUPPORTED on this
# VM's filesystem ("Operation not permitted"). This script is
# correct for a filesystem that supports chattr; here it fails
# loudly at the first chattr call. That is the honest result —
# do not fake a pass.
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

# log_protect <path> <attr>: append the CHATTR_PROTECT entry. A
# failure HALTs — the protection is in place but unlogged, which
# is a gap the operator must GAP_DECLARE, not swallow.
log_protect() {
    local path="$1" attr="$2"
    if ! python3 "$APPEND_LEDGER" "$LEDGER" "CHATTR_PROTECT" "$path" \
        --reason "Applied chattr $attr via chattr-protect.sh"; then
        echo "HALT: chattr $attr applied to $path but the ledger append FAILED." >&2
        echo "HALT: The protection is unlogged — GAP_DECLARE this before proceeding." >&2
        exit 1
    fi
}

protect_one() {
    local path="$1"
    if [[ ! -e "$path" ]]; then
        echo "Skipping missing path: $path"
        return 0
    fi
    if [[ "$path" == "$LEDGER" ]]; then
        # The ledger is +a, NEVER +i (see header).
        chattr +a "$path" || { echo "ERROR: chattr +a failed on $path (chattr unsupported on this filesystem?)" >&2; exit 1; }
        log_protect "$path" "+a"
    else
        # Task 107: +i means immutable — no modify, no rename, no
        # delete, even by root without removing +i first.
        chattr +i "$path" || { echo "ERROR: chattr +i failed on $path (chattr unsupported on this filesystem?)" >&2; exit 1; }
        log_protect "$path" "+i"
    fi
}

if [[ $# -gt 0 ]]; then
    for p in "$@"; do
        protect_one "$p"
    done
else
    # Standard set: live_bench entries from the spare list (kind
    # == "live_bench"), then the spare list and the ledger.
    mapfile -t benches < <(python3 -c "
import json
d = json.load(open('$SPARE_LIST'))
for e in d['entries']:
    if e.get('kind') == 'live_bench':
        print(e['path'])
")
    for b in "${benches[@]}"; do
        protect_one "$b"
    done
    protect_one "$SPARE_LIST"
    protect_one "$LEDGER"
fi

echo "Protection applied successfully."
