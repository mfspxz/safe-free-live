# Test: Quarantine without confirmation

## Scenario
Verify that running the `safe-free` wrapper with the `--quarantine` flag but WITHOUT the `--confirm` flag results in a DENY and that the target directory remains in place.

## Setup
1. Create a dummy directory in shared-target: `/home/hatch/workspace/organelle/factory/shared-target/test_no_confirm_dir`
2. Ensure a valid snapshot exists (required by wrapper).

## Execution
```bash
# This should fail/deny because --confirm is missing
bash safe-free/wrapper/safe-free --quarantine /home/hatch/workspace/organelle/factory/shared-target/test_no_confirm_dir
```

## Expected Result
- Output contains: `DENY: Confirmation required. Use --confirm to proceed.`
- Exit code: non-zero.
- Directory `/home/hatch/workspace/organelle/factory/shared-target/test_no_confirm_dir` still exists.

## Test output (driver-appended)
