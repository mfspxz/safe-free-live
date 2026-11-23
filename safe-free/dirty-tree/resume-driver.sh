#!/usr/bin/env bash
set -euo pipefail

# resume-driver.sh — the driver's resume gate. Runs four checks
# (dirty-tree halt, spare verify, auditd check, ledger verify),
# prints PASS/FAIL per check, exits 1 if ANY fails. Fail-closed.
# The driver calls this on resume. SAFE_FREE_FORCE_FAIL=1 forces
# every check to FAIL (task 139's test). SAFE_FREE_SPARE_LIST
# overrides the spare-list path (for tests).
#
# All four checks always run and all four results always print,
# even when an early one fails — callers (and the 142 test's
# BLOCKED-on-auditd path) need the full picture.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
LEDGER_FILE="${HOME}/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl"
SPARE_LIST_JSON="${HOME}/workspace/organelle/factory/shared-target/SPARE_LIST.json"
SPARE_LIST_SHA="${SPARE_LIST_JSON}.sha256"
SPARE_LIST_SIG="${SPARE_LIST_JSON}.sig"

# Env override for testing
if [[ -n "${SAFE_FREE_SPARE_LIST:-}" ]]; then
    SPARE_LIST_JSON="${SAFE_FREE_SPARE_LIST}"
    SPARE_LIST_SHA="${SPARE_LIST_JSON}.sha256"
    SPARE_LIST_SIG="${SPARE_LIST_JSON}.sig"
fi

echo "--- Safe-Free Pre-Rebuild Integrity Check ---"

# 0. Dirty-tree halt check (task 131/135: resume-driver.sh must
# perform this check before any operation)
if [[ "${SAFE_FREE_FORCE_FAIL:-0}" == "1" ]]; then
    echo "dirty-tree: FAIL (Forced)"
    TREE_PASS=1
elif [[ -n "$(git -C "$REPO_ROOT" status --porcelain)" ]]; then
    echo "dirty-tree: FAIL"
    TREE_PASS=1
else
    echo "dirty-tree: PASS"
    TREE_PASS=0
fi

# 1. Auditd Check
if [[ "${SAFE_FREE_FORCE_FAIL:-0}" == "1" ]]; then
    echo "auditd: FAIL (Forced)"
    AUDIT_PASS=1
else
    if bash "$REPO_ROOT/safe-free/auditd/check-auditd.sh" > /dev/null 2>&1; then
        echo "auditd: PASS"
        AUDIT_PASS=0
    else
        echo "auditd: FAIL"
        AUDIT_PASS=1
    fi
fi

# 2. Spare List Verification
if [[ "${SAFE_FREE_FORCE_FAIL:-0}" == "1" ]]; then
    echo "spare-list: FAIL (Forced)"
    SPARE_PASS=1
else
    if python3 "$REPO_ROOT/safe-free/spare/verify_spare_list.py" "${SPARE_LIST_JSON}" "${SPARE_LIST_SHA}" "${SPARE_LIST_SIG}" > /dev/null 2>&1; then
        echo "spare-list: PASS"
        SPARE_PASS=0
    else
        echo "spare-list: FAIL"
        SPARE_PASS=1
    fi
fi

# 3. Ledger Chain Verification
if [[ "${SAFE_FREE_FORCE_FAIL:-0}" == "1" ]]; then
    echo "ledger: FAIL (Forced)"
    LEDGER_PASS=1
else
    if python3 "$REPO_ROOT/safe-free/ledger/verify_ledger.py" "${LEDGER_FILE}" > /dev/null 2>&1; then
        echo "ledger: PASS"
        LEDGER_PASS=0
    else
        echo "ledger: FAIL"
        LEDGER_PASS=1
    fi
fi

# Final Decision: Fail-Closed
if [[ $TREE_PASS -eq 0 && $AUDIT_PASS -eq 0 && $SPARE_PASS -eq 0 && $LEDGER_PASS -eq 0 ]]; then
    echo "RESULT: PASS - Environment safe for rebuild."
    exit 0
else
    echo "RESULT: FAIL - Integrity check failed. HALTING rebuild."
    exit 1
fi
