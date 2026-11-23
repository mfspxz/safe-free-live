# Test: Spare Protection Enum Validation

## Goal
Verify that the `protection` field in `SPARE_LIST.json` strictly enforces the enum `["NEVER_FREE", "QUARANTINE_ONLY"]` and rejects `FREE`.

## Setup
1. Create a temporary `SPARE_LIST.json` containing a path with `"protection": "FREE"`.
2. Create a dummy `.sha256` and `.sig` (or use `SAFE_FREE_SPARE_LIST` override to point to the invalid JSON).

## Execution
Run the verification script against the invalid JSON.

```bash
# Using the override to bypass signature check for schema validation test
export SAFE_FREE_SPARE_LIST=~/workspace/tests/invalid_protection_list.json
python3 safe-free/spare/verify_spare_list.py ~/workspace/tests/invalid_protection_list.json dummy.sha dummy.sig
```

## Expected Result
The script should output `DENY` and a reason citing the schema validation failure (invalid enum value 'FREE').

## Test output (driver-appended)
