# Test: Tampered Spare List Verification

## Description
This test verifies that if a path within the `SPARE_LIST.json` is modified (tampered) but the associated `.sha256` file remains unchanged (old SHA), the `verify_spare_list.py` script correctly identifies the mismatch and returns `DENY`.

## Execution
Run the test script:
`python3 safe-free/tests/test_tampered_list.py`

## Expected Result
The script should output `DENY` and exit with code 1 because the checksum of the tampered JSON file does not match the provided SHA256 hash.

## Test output (driver-appended)
