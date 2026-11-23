# Test: verify_sha.sh

## Test Scenarios
1. **Success**: Provide a valid `SPARE_LIST.json` and its corresponding `.sha256` file.
2. **Failure (Tampered)**: Provide a `SPARE_LIST.json` that has been modified after the checksum was generated.
3. **Failure (Wrong Hash)**: Provide a valid JSON and a SHA file from a different version.

## Test Setup
- `JSON_PATH`: `/home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json`
- `SHA_PATH`: `/home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json.sha256`

## Execution Steps
1. Run `bash safe-free/spare/verify_sha.sh $JSON_PATH $SHA_PATH` -> Expect Exit 0.
2. `echo "tamper" >> $JSON_PATH`
3. Run `bash safe-free/spare/verify_sha.sh $JSON_PATH $SHA_PATH` -> Expect Exit 1.
4. Restore $JSON_PATH from snapshot.

## Test output (driver-appended)
