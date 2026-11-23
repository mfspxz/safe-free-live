# Test: Protect Build Dirs

## Objective
Verify that a directory marked with `chattr +i` cannot be moved to quarantine by the `safe-free` wrapper.

## Steps
1. Create a dummy build dir: `mkdir -p ~/workspace/shared-target/test-build`
2. Protect it: `bash safe-free/fs-protect/chattr-protect.sh ~/workspace/shared-target/test-build`
3. Attempt to quarantine: `safe-free --quarantine ~/workspace/shared-target/test-build`
4. Verify failure: The command should return a non-zero exit code and "Operation not permitted".
5. Unprotect it: `bash safe-free/fs-protect/chattr-unprotect.sh ~/workspace/shared-target/test-build`
6. Attempt to quarantine again: Should now succeed (assuming snapshot exists).

## Test output (driver-appended)
