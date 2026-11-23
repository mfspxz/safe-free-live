# Test: verify_spare_list.py - Missing rebuild_cost_min

## Objective
Verify that `verify_spare_list.py` returns `DENY` when an entry in the JSON spare list is missing the required `rebuild_cost_min` field.

## Setup
1. Create a dummy `SPARE_LIST_MISSING_COST.json` where one entry lacks `rebuild_cost_min`.
2. Generate a SHA256 hash for this file.
3. Use a valid signature file (or a mock that passes the signature check if the test allows, otherwise use a signed test list).

## Execution
```bash
export SAFE_FREE_SPARE_LIST=~/workspace/tests/SPARE_LIST_MISSING_COST.json
python3 safe-free/spare/verify_spare_list.py \
  ~/workspace/tests/SPARE_LIST_MISSING_COST.json \
  ~/workspace/tests/SPARE_LIST_MISSING_COST.sha256 \
  ~/workspace/tests/SPARE_LIST_MISSING_COST.sig
```

## Expected Result
- Output: `DENY`
- Reason: Mention of missing `rebuild_cost_min` or schema validation failure.
- Exit Code: 1

## Test output (driver-appended)
