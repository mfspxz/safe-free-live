# Cross-Check Validation Test

This test verifies the tripartite link between the Auditd log, the
Safe-Free Ledger, and the physical Quarantine directory.

## Status (2026-11-20): BLOCKED
auditd is NOT installed on this VM (no auditctl, no ausearch), so
the cross-check cannot run. The driver test recorded BLOCKED
honestly ("auditd unavailable — cross-check needs ausearch;
BLOCKED, not faked"). The script below detects the missing
ausearch first and exits BLOCKED (exit 3) without creating or
quarantining anything.

## Test logic (when auditd is live)
1. Create a dummy build directory in `shared-target`.
2. Create a snapshot fixture (the wrapper DENYs --quarantine
   with no snapshot <24h old) and remove it after.
3. Trigger the `--quarantine --confirm` action via the
   `safe-free` wrapper.
4. Retrieve the `quarantine_id`, `path`, `ts`, and `actor_pid`
   from the last line of `DELETE_LEDGER.jsonl`.
5. Query `ausearch -k protected_build` for the corresponding
   kernel event.
6. Verify:
    - The path in the ledger matches the path in the audit log.
    - The pid in the ledger (`actor_pid`) matches the audit pid.
    - The `quarantine_id` in the ledger corresponds to a
      directory in `~/workspace/quarantine/`.
    - The timestamps of the ledger entry and the quarantine
      folder creation are within 60 seconds of each other.

## Execution
Run the test script:
`bash safe-free/tests/test_cross_check.sh`
Exit 0 = all matches; exit 1 = a mismatch; exit 3 = BLOCKED
(auditd unavailable).

## Executor errors corrected
The original script called `--quarantine` without `--confirm`
(the wrapper DENYs that), created no snapshot fixture (the
wrapper DENYs that too), parsed a `"timestamp"` field that
does not exist (the field is `ts`), and never checked pid at
all despite the task requiring it. All corrected above.
