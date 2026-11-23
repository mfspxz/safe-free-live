# Test: Spare-List Costs vs REBUILD_COSTS.md (Task 130)

## Result: PASS — costs match, staleness reconciled
Run live by the orchestrator (run-test 130):

| entry | spare-list cost_min | REBUILD_COSTS.md line | match |
| --- | --- | --- | --- |
| remediator-build | 9999 | `remediator-build \| 9999 \| NEVER \| ...` | yes |
| mongo-atlas | 31 | `mongo-atlas \| 31 \| HIGH \| ...` | yes |
| oq1-composed-regression | 9999 | `oq1-composed-regression \| 9999 \| NEVER \| ...` | yes |
| fed-tools | 9999 | `fed-tools \| 9999 \| NEVER \| ...` | yes |
| losttech-w2-j1-bench | 9999 | `losttech-w2-j1-bench \| 9999 \| NEVER \| ...` | yes |
| losttech-w4-j2 | 9999 | `losttech-w4-j2 \| 9999 \| NEVER \| ...` | yes |
| losttech-w6-bench | 9999 | `losttech-w6-bench \| 9999 \| NEVER \| ...` | yes |

## Reconciliation applied (the stale entries)
- **remediator-build rebuild_cmd:** `NEVER` → the 116 command
  (`CARGO_BUILD_JOBS=2 CARGO_TARGET_DIR=... cargo test`).
  rebuild_inputs_hash + output_hash populated from the 117
  provenance record (3973e477… / 326e60c3…).
- **oq1-composed-regression rebuild_cmd:** `NEVER` → the 122
  command (`CARGO_TARGET_DIR=... cargo test` in either unit
  worktree).
- Costs were already matching (9999s + mongo 31) — no cost
  change was needed.

## SF-INC-003 (the recovery that made this task)
The 130 executor applied the two command fixes by
OVERWRITING the live `SPARE_LIST.json` with a bare 4-field
list (relative paths, no schema, no signature) — destroying
the v2 list. Full account:
`safe-free/ledger/INCIDENT-003-SPARE-LIST-OVERWRITE.md`.
Evidence (the executor's list, verbatim):
`safe-free/tests/evidence-fake-spare-list-130.json`.
Recovery: rebuilt from `SPARE_LIST.example.json` values +
the 116/122 commands + the 117 hashes, re-signed, verifier
ALLOW. New sha 1f97ad634136ab2e…; ledger seq 40
SPARE_LIST_UPGRADE_V2 records it. The two executor test
docs (procedure stubs, no results) were deleted; this doc
replaces them.
