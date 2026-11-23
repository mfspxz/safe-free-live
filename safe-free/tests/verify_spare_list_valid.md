# Test: verify_spare_list.py Valid Case

## Description
Verify that `verify_spare_list.py` returns `ALLOW` and exit code 0 when provided with a JSON list that matches its SHA256 checksum and possesses a valid cryptographic signature.

## Execution
```bash
# The driver must provide a signed SPARE_LIST.json, .sha256, and .sig
python3 safe-free/tests/test_verify_spare_list_valid.py
```

## Expected Result
- Output contains `ALLOW`.
- Exit code is `0`.

## Test output (driver-appended)
