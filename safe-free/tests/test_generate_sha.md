# Test: generate_sha.sh

## Description
Verify that `generate_sha.sh` correctly creates a sha256sum file for the `SPARE_LIST.json` located in the shared-target directory.

## Setup
1. Create a dummy `SPARE_LIST.json` in the target directory.
2. Set `SAFE_FREE_TARGET_ROOT` to the test directory.

## Execution
`bash safe-free/spare/generate_sha.sh`

## Expected Result
- `SPARE_LIST.json.sha256` is created.
- The hash in the file matches the actual sha256 of `SPARE_LIST.json`.

## Test output (driver-appended)
