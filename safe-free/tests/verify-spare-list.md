# Test: safe-free --verify-spare-list

## Objective
Verify that the `safe-free` wrapper correctly invokes `verify_spare_list.py` and propagates the ALLOW/DENY result and exit code.

## Test Scenarios
1. **Valid List**: Provide a signed, valid `SPARE_LIST.json`. Expect `ALLOW` and exit 0.
2. **Invalid Signature**: Provide a list with a corrupted `.sig` file. Expect `DENY` and exit 1.
3. **Missing Files**: Remove `.sha256` file. Expect `DENY` and exit 1.
4. **Env Override**: Set `SAFE_FREE_SPARE_LIST` to a test fixture. Expect verification of the fixture.

## Execution
```bash
# Scenario 1
bash safe-free/wrapper/safe-free --verify-spare-list

# Scenario 2 — NEVER corrupt the live .sig. Copy the trio to /tmp first:
T=$(mktemp -d)
cp /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json* "$T/"
echo "corrupt" > "$T/SPARE_LIST.json.sig"
SAFE_FREE_SPARE_LIST="$T/SPARE_LIST.json" bash safe-free/wrapper/safe-free --verify-spare-list
rm -rf "$T"

# Scenario 4
export SAFE_FREE_SPARE_LIST=/home/hatch/workspace/safe-free/tests/fixtures/test_list.json
bash safe-free/wrapper/safe-free --verify-spare-list
```

## Test output (driver-appended)
