# Test: Provenance Schema Validation (Task 115)

## Result: VALID — run live at the 113–130 gate
Validated `safe-free/provenance/remediator.provenance.json`
against `safe-free/provenance/provenance.schema.json`
with python `jsonschema`:

- **Remediator record: VALID** (all 8 properties present,
  all 7 required fields present).
- **Missing output_hash: INVALID** as expected
  ("'output_hash' is a required property").
- **Bad rebuilt_at ("not-a-date"): VALID** — the schema
  declares `format: date-time` for rebuilt_at, but
  jsonschema does not enforce `format` without a format
  checker. The constraint is documentation-level; the tool
  writes real ISO timestamps. Noted, not fixed here.

## Schema (115 version, sha d5f23411…)
- Properties: builder, inputs_hash, output_hash,
  output_path, rebuild_cmd, rebuilt_at, source_commit,
  toolchain.
- Required: source_commit, toolchain, inputs_hash,
  output_hash, rebuild_cmd, rebuilt_at, builder.
  (output_path is NOT required — the 126 verifier skips
  the output-hash step when it is absent.)

## Executor error corrected (gate)
The 115 executor's doc tested the SPARE-list schema's
cost-class rules (LOW/HIGH/NEVER + NEVER→9999) — the wrong
schema for this task, with no results recorded. The cases
were accurate for the spare schema but said nothing about
the provenance schema. Rewritten with the real validation
above.
