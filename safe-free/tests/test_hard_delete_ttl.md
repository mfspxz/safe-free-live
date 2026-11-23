# Test: Hard Delete Before TTL

**Objective**: Verify that the `safe-free` wrapper denies a `--hard-delete` request if the item has not yet exceeded its required Time-To-Live (TTL) in quarantine.

**Setup**:
1. Create a dummy file in `shared-target`.
2. Quarantine the file using `safe-free --quarantine <path>`.
3. Attempt to `--hard-delete` the item immediately (or before the TTL defined in the quarantine metadata).

**Expected Result**:
- The `safe-free` wrapper must output `DENY` (or a similar error message indicating TTL has not elapsed).
- The file must still exist within the `~/workspace/quarantine/` directory.
- No entry for `HARD_DELETE` should appear in the `DELETE_LEDGER.jsonl` for this specific operation.

## Test output (driver-appended)
