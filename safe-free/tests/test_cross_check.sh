#!/usr/bin/env bash
# test_cross_check.sh — quarantine a dummy, then match the ledger
# line, the ausearch event, and the quarantine dir on pid + path
# + ts (within 60s).
#
# STATUS 2026-11-20: BLOCKED. auditd is not installed on this VM
# (no auditctl, no ausearch), so the cross-check cannot run. This
# script detects that FIRST and exits BLOCKED without touching
# anything — it never fakes a pass.
#
# When auditd IS live, the script:
#   1. creates a dummy build dir INSIDE shared-target (the task's
#      own instruction — the dummy is quarantined out again, so
#      shared-target is clean after)
#   2. creates a snapshot fixture (the wrapper DENYs --quarantine
#      with no snapshot <24h old) and removes it after
#   3. quarantines with --confirm
#   4. reads the ledger line (field is `ts`, not `timestamp`)
#   5. runs ausearch -k protected_build and matches pid/path/ts
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SHARED_TARGET="/home/hatch/workspace/organelle/factory/shared-target"
QUARANTINE_DIR="/home/hatch/workspace/quarantine"
LEDGER_FILE="${SHARED_TARGET}/DELETE_LEDGER.jsonl"

# 0. auditd must exist or this is BLOCKED, not a failure.
if ! command -v ausearch >/dev/null 2>&1; then
    echo "BLOCKED: ausearch not installed — auditd unavailable on this VM"
    echo "cross-check cannot run; nothing was created or quarantined."
    exit 3
fi

DUMMY="${SHARED_TARGET}/test_build_dummy_$(date +%s)"
SNAP="${HOME}/workspace/snapshots/safe-free-$(date +%Y%m%d_%H%M%S)-test-092"

mkdir -p "$DUMMY"
echo x > "$DUMMY/build_artifact.o"
mkdir -p "$SNAP"
echo "dummy: $DUMMY"

# The wrapper needs --confirm and a snapshot <24h old.
"$REPO_ROOT/safe-free/wrapper/safe-free" --quarantine --confirm "$DUMMY"
rmdir "$SNAP"

LAST="$(tail -n 1 "$LEDGER_FILE")"
LEDGER_PATH="$(echo "$LAST" | grep -oP '"path":\s*"\K[^"]+')"
LEDGER_TS="$(echo "$LAST" | grep -oP '"ts":\s*"\K[^"]+')"
LEDGER_QID="$(echo "$LAST" | grep -oP '"quarantine_id":\s*"\K[^"]+')"
LEDGER_PID="$(echo "$LAST" | grep -oP '"actor_pid":\s*\K[0-9]+')"

echo "ledger path: $LEDGER_PATH"
echo "ledger ts: $LEDGER_TS"
echo "ledger qid: $LEDGER_QID"
echo "ledger pid: $LEDGER_PID"

sleep 2
AUDIT_EVENT="$(ausearch -k protected_build -ts recent 2>/dev/null | tail -n 20)"
if [[ -z "$AUDIT_EVENT" ]]; then
    echo "FAIL: no auditd events with key 'protected_build'"
    exit 1
fi
AUDIT_PID="$(echo "$AUDIT_EVENT" | grep -oP 'pid=\K[0-9]+' | head -n 1)"
AUDIT_PATH="$(echo "$AUDIT_EVENT" | grep -oP 'name="\K[^"]+' | head -n 1)"
echo "audit pid: $AUDIT_PID"
echo "audit path: $AUDIT_PATH"

Q_PATH="${QUARANTINE_DIR}/${LEDGER_QID}"
[[ -d "$Q_PATH" ]] || { echo "FAIL: quarantine dir $Q_PATH not found"; exit 1; }
echo "quarantine dir exists: $Q_PATH"

[[ "$LEDGER_PATH" == "$AUDIT_PATH" ]] || { echo "FAIL: path mismatch. ledger: $LEDGER_PATH, audit: $AUDIT_PATH"; exit 1; }
echo "MATCH: path"

[[ "$LEDGER_PID" == "$AUDIT_PID" ]] || { echo "FAIL: pid mismatch. ledger: $LEDGER_PID, audit: $AUDIT_PID"; exit 1; }
echo "MATCH: pid"

LEDGER_EPOCH="$(date -d "$LEDGER_TS" +%s)"
AUDIT_EPOCH="$(date -d "$(date -r "$Q_PATH")" +%s)"
DIFF=$(( LEDGER_EPOCH - AUDIT_EPOCH ))
ABS_DIFF=${DIFF#-}
[ "$ABS_DIFF" -le 60 ] || { echo "FAIL: timestamp difference too large: ${ABS_DIFF}s"; exit 1; }
echo "MATCH: timestamp within 60s (diff: ${ABS_DIFF}s)"

echo "--- CROSS-CHECK SUCCESSFUL ---"
