# Test: Quarantine Spare Directory (DENY)

## Description
Verify that the `safe-free` wrapper denies the quarantine of a directory listed in the signed `SPARE-LIST.json` and ensures the directory remains in place.

## Setup
1. Ensure `SPARE_LIST.json` contains a path to a test directory (e.g., `/home/hatch/workspace/organelle/factory/shared-target/spare-test-dir`).
2. Create the directory: `mkdir -p /home/hatch/workspace/organelle/factory/shared-target/spare-test-dir`.
3. Ensure a valid snapshot exists (required by wrapper).

## Execution
Run the following command:
```bash
safe-free --quarantine /home/hatch/workspace/organelle/factory/shared-target/spare-test-dir --confirm
```

## Expected Result
- The command must print `DENY` (or a similar error message indicating the path is spare-listed).
- The exit code must be non-zero.
- The directory `/home/hatch/workspace/organelle/factory/shared-target/spare-test-dir` must still exist and not be moved to `~/workspace/quarantine/`.

## Test output (driver-appended)
