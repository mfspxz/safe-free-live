# OQ-1 Rebuild (Task 122)

## rebuild_cmd
`rebuild_cmd: CARGO_TARGET_DIR=~/workspace/organelle/factory/shared-target/oq1-composed-regression cargo test`
— run in either unit worktree
(`~/workspace/organelle/factory/worktrees/oq1-composed-regression-u1`
or `-u2`). Both units share the per-job target dir, so one
run recreates it.

## rebuild_path
`~/workspace/organelle/factory/shared-target/oq1-composed-regression`
— the per-job cargo target dir for the OQ-1 factory job.
Currently ABSENT (deleted ~16:20Z Nov 20, GAP_DECLARED seq
4 covers remediator; the OQ-1 loss is recorded in the
incident doc + spare list).

## What OQ-1 is
"OQ-1 Composed regression: echo pipeline (2 units, Rust
only) — proves the existing Composed path is unchanged by
the typed-crate fix" (workorder.txt, verbatim). Job dir:
`~/workspace/organelle/factory/jobs/oq1-composed-regression/`
— workorder, state.json (u1 + u2 both done),
test_results.json (10 passed, 0 failed), assembly/
(Cargo.toml/lock, src/lib.rs, u1.rs, u2.rs, receipt.json),
receipts/ (composition.json, units/). Unit worktrees still
exist (u1 + u2, with assignment.json files).

## Evidence chain (the command is found, not invented)
1. Both unit assignments carry `"test_cmd": "cargo test"`
   verbatim (`worktrees/oq1-composed-regression-u1/` and
   `-u2/assignment.json`).
2. `workers/worker.py` runs `assignment["test_cmd"]` via
   `run_tests()` in the unit worktree (call sites lines
   421 + 447).
3. `run_tests()` (worker.py lines 298–303) sets
   `CARGO_TARGET_DIR` to
   `~/workspace/organelle/factory/shared-target/{job}`,
   where job = worktree basename minus the trailing
   `-u{N}` — for `oq1-composed-regression-u1`, job =
   `oq1-composed-regression`. That IS the deleted dir.
4. The factory convention is per-job target dirs (the
   local-factory-lane skill: "Keep build caches per job,
   never share one target directory across jobs").

## The assembly is a different build
The scheduler (`scheduler/src/assemble.rs`) runs `cargo
test` inside `assembly/` with its own RELATIVE `target/`
(the composition receipt's test binary path is
`target/debug/deps/assembly-...`). The assembly test does
NOT recreate `shared-target/oq1-composed-regression` — only
the unit-work command above does.

## Cost: unmeasured, 9999 stands
The unit receipt (u1, elapsed 161.9s) includes model
generation + test, not a clean rebuild; the composition
elapsed (219s) is the assembly test. Neither is a
from-scratch rebuild time, so no cost is invented.
`rebuild_cost_min` stays 9999 / class NEVER until a timed
rebuild measures it.

## Staleness flagged (for 124 / 130)
The live spare list still says `rebuild_cmd: NEVER` for
oq1-composed-regression — now WRONG, the command is found.
REBUILD_COSTS.md's oq1 row is updated in this commit with
the found command; task 130 reconciles the spare list via
`update_spare_list.sh` (same as the remediator staleness
flagged at 116).

## Executor note
The 122 executor's doc had no literal `rebuild_cmd` key
and no search evidence ("no build script was provided in
the context"). It also gutted REBUILD_COSTS.md (48 lines
→ 6) — restored byte-identical from HEAD, then the oq1
row updated with the found command.
