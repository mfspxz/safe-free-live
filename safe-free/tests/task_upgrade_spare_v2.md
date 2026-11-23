# Test: Spare List Schema Upgrade v2

## Description
Verify that the existing spare list is upgraded to schema v2 (adding `rebuild_cost`) and logged in the ledger.

## Test Steps
1. Setup a v1 `SPARE_LIST.json` (missing `rebuild_cost`).
2. Run `python3 safe-free/spare/verify_spare_list.py`.
3. Expect `DENY` due to missing v2 fields.
4. Apply the upgrade (the provided JSON update).
5. Run `python3 safe-free/ledger/append_ledger.py /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl SPARE_LIST_UPGRADE_V2 /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json --reason "Upgrade to schema v2"`.
6. Run `python3 safe-free/spare/verify_spare_list.py` again.
7. Expect `ALLOW`.

## Test output (driver-appended)
