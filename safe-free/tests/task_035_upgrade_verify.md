# Task 035: Upgrade Spare List to Schema v2

## Description
Verify the signed spare list at shared-target root against the v2 schema. Ensure `schema_version: 2` is present and all entries contain `rebuild_cost`.

## Verification Steps
1. Run `python3 safe-free/spare/verify_spare_list.py /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json.sha256 /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json.sig`
2. Verify ledger contains `SPARE_LIST_UPGRADE_V2` entry.

## Test output (driver-appended)
