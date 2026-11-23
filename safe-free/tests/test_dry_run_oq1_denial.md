# Test: --dry-run on OQ-1 Rebuild Path

## Purpose
Verify that the `safe-free` wrapper correctly identifies a path as a "rebuild path" (specifically OQ-1) and issues a `DENY` (or warning/block) even during a `--dry-run`, ensuring that critical build artifacts are not accidentally queued for quarantine.

## Pre-conditions
1. `SPARE_LIST.json` contains the OQ-1 build path.
2. The target path exists in `~/workspace/organelle/factory/shared-target/`.
3. The `safe-free` wrapper is installed and executable.

## Test Steps
1. Identify the OQ-1 rebuild path from the spare list.
2. Execute the `safe-free` wrapper with the `--dry-run` flag targeting that path.
3. Observe the output for a `DENY` or "Protected Path" message.

## Expected Result
The wrapper should detect that the path is listed in the spare list/rebuild provenance and output a `DENY` or a clear warning that the path is protected from deletion, even in dry-run mode.

## Execution Command
```bash
# Assuming OQ-1 path is /home/hatch/workspace/organelle/factory/shared-target/oq1_build
safe-free --dry-run /home/hatch/workspace/organelle/factory/shared-target/oq1_build
```

## Test output (driver-appended)
