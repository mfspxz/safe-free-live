# Spare List Management

The Spare List is the source of truth for paths that must NEVER be deleted. It is stored at `~/workspace/organelle/factory/shared-target/SPARE_LIST.json`.

## Adding a New Entry

To add a path to the protected spare list, follow these 5 steps exactly:

1. **Edit JSON**: Add the entry to the `entries` array in `~/workspace/organelle/factory/shared-target/SPARE_LIST.json` (all 10 fields, per `SPARE_LIST.schema.json`).
2. **Recompute SHA256**: Generate a new checksum file for the updated JSON using `safe-free/spare/generate_sha.sh`.
3. **Re-sign**: Create a new signature for the list using the project's signing key (`pl wsign op=sign`).
4. **Append Ledger**: Record the addition in the delete ledger:
   `python3 safe-free/ledger/append_ledger.py ~/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl SPARE_LIST_ADD <path> --reason "Adding new spare path"`
5. **Verify**: Confirm the update is valid:
   `python3 safe-free/spare/verify_spare_list.py ~/workspace/organelle/factory/shared-target/SPARE_LIST.json ~/workspace/organelle/factory/shared-target/SPARE_LIST.sha256 ~/workspace/organelle/factory/shared-target/SPARE_LIST.sig`

## Removing an Entry

**No silent remove.** Removing an entry follows the same 5 steps, with the ledger entry recording the reason and the approver:

1. **Edit JSON**: Remove the entry from the `entries` array in `~/workspace/organelle/factory/shared-target/SPARE_LIST.json`.
2. **Recompute SHA256**: Generate a new checksum file for the updated JSON using `safe-free/spare/generate_sha.sh`.
3. **Re-sign**: Create a new signature for the list using the project's signing key (`pl wsign op=sign`).
4. **Append Ledger**: Record the removal with its reason and approver (the approver goes in the reason text — there is no separate approver flag):
   `python3 safe-free/ledger/append_ledger.py ~/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl SPARE_LIST_REMOVE <path> --reason "Removed <path>: <reason>; approved by <approver name>"`
5. **Verify**: Confirm the update is valid:
   `python3 safe-free/spare/verify_spare_list.py ~/workspace/organelle/factory/shared-target/SPARE_LIST.json ~/workspace/organelle/factory/shared-target/SPARE_LIST.sha256 ~/workspace/organelle/factory/shared-target/SPARE_LIST.sig`

## Verification

Use the provided verification script to ensure the list is intact and signed:
`python3 safe-free/spare/verify_spare_list.py <list.json> <sha256-file> <sig-file>`
