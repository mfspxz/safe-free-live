# Test: Spare-List Provenance Coverage (Task 129)

## Result: PASS — all 7 entries covered
Run live by the orchestrator (run-test 129 + the coverage
tool agree):

| entry | covered by |
| --- | --- |
| remediator-build | `remediator-rebuild.md` + `remediator.provenance.json` |
| mongo-atlas | `mongo-atlas-rebuild.md` (also UNKNOWN-flagged: rebuild_cmd UNKNOWN_NEEDS_USER) |
| oq1-composed-regression | `oq1-rebuild.md` |
| fed-tools | `fed-tools.md` (created at 129) |
| losttech-w2-j1-bench | `losttech-w2-j1-bench.md` (created at 129) |
| losttech-w4-j2 | `losttech-w4-j2.md` (created at 129) |
| losttech-w6-bench | `losttech-w6-bench.md` (created at 129) |

## Why the driver failed twice
The run-test matches by filename: the first dash-segment of
the entry basename must appear in a provenance filename.
`live-bench.md` documents all four benches, but its name
contains neither "fed" nor "losttech", so the four bench
entries showed as missing (verdict FAIL, twice). The fix is
real per-bench provenance files (above), each with the
bench's verified size + contents + NEVER/NEVER + TODO —
not a test change and not a false UNKNOWN flag.

## The coverage tool
`safe-free/spare/verify_provenance_coverage.py` implements
the same rule as the run-test (first dash-segment match OR
UNKNOWN flag) and prints ALLOW/DENY. It resolves the
provenance dir from its own location and honours
SAFE_FREE_SPARE_LIST.

## Executor errors corrected
- The executor's checker read `data['spares']` (the schema
  key is `entries`) so it iterated an empty list and ALLOW'd
  everything; looked for provenance in
  `shared-target/provenance/` (does not exist); checked a
  nonexistent `status` field; and matched on `output_path`
  (which names the provenance file, never the spare path).
- Its two test docs described mock fixtures that don't exist
  and a CLI the script doesn't accept; one pasted a fake
  "RESULT: PASS" in prose (the 025 pattern) while the real
  driver sections said FAIL twice. All three artifacts
  deleted; the tool rewritten real, this doc rewritten.
