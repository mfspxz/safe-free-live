# Test: safe-free --help

Verify that the `safe-free` wrapper prints the Spec B CLI contract verbatim when `--help` is passed or no arguments are provided.

## Test Steps
1. Run `safe-free --help` and verify output matches Spec B.
2. Run `safe-free` (no args) and verify output matches Spec B.
3. Run `safe-free --invalid` and verify it prints the help message and exits 1.

## Test output (driver-appended)
