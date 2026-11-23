# Test: --dry-run on mongo-atlas build dir

## Scenario
Attempt to quarantine the `mongo-atlas` build directory using the `safe-free` wrapper with the `--dry-run` flag. The system must identify this path as a "Spare" (protected) and trigger a `SPARE_DENY` action due to the high rebuild cost associated with this target.

## Prerequisites
- `SPARE_LIST.json` contains the `mongo-atlas` build directory path.
- `DELETE_LEDGER.jsonl` is initialized.
- `SAFE_FREE_SPARE_LIST` environment variable is set to the test spare list if applicable.

## Execution
```bash
# Define the target path (example path from provenance/REBUILD_COSTS.md)
TARGET_PATH="/home/hatch/workspace/organelle/factory/shared-target/builds/mongo-atlas"

# Run the wrapper in dry-run mode
safe-free --dry-run --quarantine "$TARGET_PATH"
```

## Expected Result
1. The wrapper identifies the path in the signed spare list.
2. The wrapper checks the rebuild cost (marked as HIGH in `REBUILD_COSTS.md`).
3. The operation is DENIED.
4. A `SPARE_DENY` entry is recorded in the ledger.
5. Output explicitly states the denial reason.

## Test output (driver-appended)
```

ACCEPT: PASS
