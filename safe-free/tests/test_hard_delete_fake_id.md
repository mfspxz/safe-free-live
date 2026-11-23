# Test: --hard-delete with fake quarantine_id = DENY

## Objective
Verify that the `safe-free` wrapper denies a `--hard-delete` request if the provided `quarantine_id` does not exist in the `DELETE_LEDGER.jsonl` as a `QUARANTINE` action.

## Prerequisites
- A functioning `safe-free` wrapper.
- A `DELETE_LEDGER.jsonl` located at `/home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl`.
- A snapshot of the shared-target root taken within the last 24 hours.
- A dummy file in the quarantine directory for a valid test case, and a non-existent ID for the failure case.

## Test Steps
1. **Setup**:
   - Ensure `~/workspace/quarantine/` exists.
   - Create a dummy file `~/workspace/quarantine/valid_id_file`.
   - Manually append a `QUARANTINE` entry to the ledger for `valid_id_file` using `append_ledger.py`.
2. **Execution (The Failure Case)**:
   - Run `safe-free --hard-delete --quarantine-id NON_EXISTENT_ID_123`
3. **Expectation**:
   - The wrapper must check the ledger.
   - Since `NON_EXISTENT_ID_123` is not in the ledger as a `QUARANTINE` action, the command must exit with a non-zero status.
   - The output must explicitly state that the quarantine ID was not found or is invalid.
   - No files should be deleted from the filesystem.

## Test Commands
```bash
# Setup (Driver)
export LEDGER="/home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl"
python3 safe-free/ledger/append_ledger.py "$LEDGER" QUARANTINE "/home/hatch/workspace/quarantine/valid_id_file" --quarantine-id VALID_ID_001

# The Actual Test
safe-free --hard-delete --quarantine-id NON_EXISTENT_ID_123
```

## Test output (driver-appended)
