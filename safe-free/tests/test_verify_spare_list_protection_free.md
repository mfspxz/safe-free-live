# Test: Verify Spare List Protection 'FREE'

## Objective
Ensure that `verify_spare_list.py` returns `DENY` when an entry in the spare list has `protection: "FREE"`. 
According to the safety architecture, only `PROTECTED` is valid for spare-listed items to prevent accidental deletion; "FREE" is logically inconsistent with being on the spare list (which is the "do not delete" list).

## Setup
1. Create a dummy `test_spare.json` with one entry where `protection` is set to `FREE`.
2. Generate a SHA256 hash of this file.
3. Use a dummy signature file (the script should fail on the protection check before or during validation).

## Command
```bash
export SAFE_FREE_SPARE_LIST=~/workspace/safe-free/tests/test_spare.json
python3 safe-free/spare/verify_spare_list.py \
  ~/workspace/safe-free/tests/test_spare.json \
  ~/workspace/safe-free/tests/test_spare.sha256 \
  ~/workspace/safe-free/tests/test_spare.sig
```

## Expected Result
The script must output `DENY` and a reason citing the invalid protection level `FREE` for a spare-listed item.

## Test output (driver-appended)
