# Test: generate_sha.sh

## Description
Verify that `generate_sha.sh` correctly creates a sha256 checksum of the `SPARE_LIST.json` located in the shared-target directory.

## Test Steps
1. Setup a mock `SPARE_LIST.json` in a temporary shared-target directory.
2. Set `SAFE_FREE_TARGET_ROOT` to that directory.
3. Execute `bash safe-free/spare/generate_sha.sh`.
4. Verify `SPARE_LIST.json.sha256` exists and contains the correct hash.

## Test output (driver-appended)
