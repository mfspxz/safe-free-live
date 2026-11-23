# Test: Wire Rebuild to Ledger

## Objective
Verify that running `record_provenance.py` creates a provenance
JSON file and appends a `REBUILD` entry to the
`DELETE_LEDGER.jsonl` carrying the path, rebuild_cmd,
output_hash, and inputs_hash.

## Test procedure (driver/run-test.sh, case 090)
The provenance file goes in `driver/logs/test-tmp` — never in
shared-target (a dummy artifact does not belong in the
protected root):

```bash
python3 safe-free/provenance/record_provenance.py \
  driver/logs/test-tmp/dummy.provenance.json \
  test-commit test-toolchain test-inputs test-output "echo build"
grep -q "REBUILD" ~/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl
python3 safe-free/ledger/verify_ledger.py ~/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl
```

## Result (2026-11-20)
`run-test 090: PASS`. The provenance JSON was created and
ledger seq 10 REBUILD was appended: `path` is the provenance
file, and the `reason` carries `rebuild_cmd`, `output_hash`,
and `inputs_hash`. Chain verifies OK.

## Gate fix (2026-11-20, task 071–095 gate)
The ledger tool was called by the relative path
`safe-free/ledger/append_ledger.py`, which only works when the
CWD is the repo root. Fixed: the tool path is now derived from
the script's own location (`__file__` → repo root).

## Notes
- Ledger lines are JSON objects; a REBUILD entry is a line whose
  `action` field is `REBUILD`, not a line starting with REBUILD.
- The provenance schema here is provisional: `output_path`
  currently names the provenance file itself. The real schema
  (artifact path vs provenance file) lands at tasks 113–130.

## Executor errors corrected
The original doc told the reader to write the dummy artifact
INSIDE shared-target and claimed a ledger line "starts with
REBUILD". Both corrected above.
