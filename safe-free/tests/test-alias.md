# Test: safe-free-alias.sh

## Description
Verify that sourcing `safe-free-alias.sh` in an interactive shell prevents the use of `rm`, but does not affect non-interactive script execution.

## Test Steps
1. Start an interactive bash shell.
2. Source `safe-free/wrapper/safe-free-alias.sh`.
3. Attempt to run `rm some_test_file`.
4. Verify the output is "Use safe-free, not rm" and the exit code is non-zero.
5. Run a script containing `rm` (without sourcing the alias file).
6. Verify the script's `rm` behaves as the system default (or is blocked by other system protections), proving the alias is interactive-only.

## Test output (driver-appended)
