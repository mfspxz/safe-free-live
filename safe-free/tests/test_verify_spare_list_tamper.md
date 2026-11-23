# Test: --verify-spare-list with tampered list

## Goal
Verify that `safe-free/spare/verify_spare_list.py` returns `DENY` and exits with code 1 when the `SPARE_LIST.json` file is modified after the signature was generated.

## Setup
1. Create a valid `SPARE_LIST.json` and its corresponding `.sha256` and `.sig` files using the existing toolchain.
2. Create a copy of these files for the test.
3. Modify one character in the copy of `SPARE_LIST.json` (tampering).

## Execution
Run the verification script against the tampered files:
```bash
python3 safe-free/spare/verify_spare_list.py \
  ~/workspace/tests/tampered/SPARE_LIST.json \
  ~/workspace/tests/tampered/SPARE_LIST.json.sha256 \
  ~/workspace/tests/tampered/SPARE_LIST.json.sig
```

## Expected Result
- Output: `DENY` followed by a reason (e.g., "SHA256 mismatch" or "Signature invalid").
- Exit Code: 1.

## Test output (driver-appended)
