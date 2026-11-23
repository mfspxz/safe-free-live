# Test: verify_spare_list.py

## Setup
1. Create a dummy `SPARE_LIST.json` matching the schema.
2. Generate a SHA256 sum of that file.
3. Create a dummy `.sig` file.

## Test Cases
1. **Valid Case**: Pass correct JSON, SHA, and SIG. Expected: `ALLOW`.
2. **Invalid JSON**: Pass malformed JSON. Expected: `DENY`.
3. **SHA Mismatch**: Modify JSON after SHA generation. Expected: `DENY`.
4. **Missing SIG**: Pass non-existent path for SIG. Expected: `DENY`.

## Test output (driver-appended)
