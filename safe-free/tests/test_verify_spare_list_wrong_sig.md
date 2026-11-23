# Test: verify_spare_list.py - Valid List + Wrong Signature

## Purpose
Verify that `verify_spare_list.py` returns `DENY` and exits with code 1 when the `SPARE_LIST.json` is valid but the provided signature file does not match the content.

## Setup
1. Create a valid `test_spare_list.json`.
2. Generate a valid SHA256 hash of that file.
3. Create a dummy signature file containing random bytes (not a valid Ed25519 signature of the hash).

## Execution
```bash
# Set environment override for testing
export SAFE_FREE_SPARE_LIST=~/workspace/tests/test_spare_list.json

# Run verification with a fake signature file
python3 safe-free/spare/verify_spare_list.py \
  ~/workspace/tests/test_spare_list.json \
  ~/workspace/tests/test_spare_list.sha256 \
  ~/workspace/tests/wrong_sig.sig
```

## Expected Result
- Output: `DENY` followed by a reason (e.g., "Signature verification failed").
- Exit Code: `1`

## Test output (driver-appended)
