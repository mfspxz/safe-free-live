# Test: Ledger Tamper Detection and Recovery

## Objective
Verify that `verify_ledger.py` detects a single-character modification in the `DELETE_LEDGER.jsonl` file and that the system can be restored via backup/snapshot.

## Test Setup
- Ledger file: `/home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl`
- Backup: Created via `bash safe-free/ledger/backup-ledger.sh`
- Snapshot: Created via `bash safe-free/snapshot/snapshot.sh --window-id tamper-test`

## Execution Steps
1. **Baseline**: Run `python3 safe-free/ledger/verify_ledger.py` to ensure the ledger is currently `OK`.
2. **Tamper**: Use `sed` or a text editor to change exactly one character in a JSON entry (e.g., changing a digit in a hash or a character in the `ACTION` field) in the ledger file.
3. **Verify**: Run `python3 safe-free/ledger/verify_ledger.py`.
4. **Restore**: Restore the ledger from the backup or snapshot.
5. **Final Verify**: Run `python3 safe-free/ledger/verify_ledger.py` to ensure it returns to `OK`.

## Expected Results
- Step 3 must print `FAIL at <seq>` where `<seq>` is the index of the tampered line.
- Step 5 must print `OK`.

## Test output (driver-appended)
