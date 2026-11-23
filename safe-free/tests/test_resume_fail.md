# Test: Resume Driver Failure and Recovery (Task 143)

## Result: PASS — run live by the driver
- **Tamper:** the live `SPARE_LIST.json.sha256` was replaced
  with `deadbeef` (backup kept). `resume-driver.sh` →
  spare-list FAIL, `RESULT: FAIL`, exit 1. **Tamper halted
  resume: yes.**
- **Restore:** the .sha256 was restored from the backup.
  `sha256sum -c` → `SPARE_LIST.json: OK`. Live list sha
  unchanged: 1f97ad634136ab2e…
- **Ledger footprint:** the tampered verify appended
  **seq 41 SPARE_VERIFY_FAIL** ("SHA256 mismatch: expected
  deadbeef, got 1f97ad63…") — the fail-closed machinery
  logging the broken list. It stands (append-only).

## What "confirm PASS again" means here
The task text says "Restore spare, confirm PASS again."
The restore is confirmed by sha256sum -c OK + the verifier
ALLOWing the list — NOT by a full resume-driver.sh PASS,
which is impossible on this VM (auditd is not installed
and the tree is dirty during a driver run). The run-test
verifies the sha, which is the part the tamper broke.

## Executor error corrected
The executor's doc claimed step 5 would show "All checks
PASS... exit 0" after the restore — impossible here (see
above). Rewritten at the 131–144 gate with the real
procedure, results, and the seq-41 footprint.
