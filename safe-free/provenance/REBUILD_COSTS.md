# Rebuild Costs (Task 124 — created early at 120, owned by 124)

Table: path | cost_min | class | rebuild_cmd | provenance file | status.
Costs come from the live SPARE_LIST.json unless noted. Task 130
verifies the spare list matches this table — no silent mismatch.

| path | cost_min | class | rebuild_cmd | provenance file | status |
| --- | --- | --- | --- | --- | --- |
| remediator-build | 9999 | NEVER | `CARGO_BUILD_JOBS=2 CARGO_TARGET_DIR=~/workspace/organelle/factory/shared-target/remediator-build cargo test` (found at 116) | `remediator.provenance.json` | NEVER sentinel (cost unmeasured) |
| mongo-atlas | 31 | HIGH | UNKNOWN_NEEDS_USER | none yet (created by the 120 rebuild) | MEASURED (from user, per task 125; timer proof pending) |
| oq1-composed-regression | 9999 | NEVER | `CARGO_TARGET_DIR=~/workspace/organelle/factory/shared-target/oq1-composed-regression cargo test` in either unit worktree (found at 122) | none | NEVER sentinel (cost unmeasured) |
| fed-tools | 9999 | NEVER | NEVER | none | NEVER sentinel (no rebuild path) |
| losttech-w2-j1-bench | 9999 | NEVER | NEVER | none | NEVER sentinel (no rebuild path) |
| losttech-w4-j2 | 9999 | NEVER | NEVER | none | NEVER sentinel (no rebuild path) |
| losttech-w6-bench | 9999 | NEVER | NEVER | none | NEVER sentinel (no rebuild path) |

## Notes (ESTIMATE vs MEASURED — task 125)
- **No cost in this table is an ESTIMATE.** The 9999s are
  NEVER-class sentinels, not duration estimates. The only
  duration in the table is the mongo-atlas 31, and it is
  MEASURED (from user).
- **mongo-atlas 31: MEASURED (from user, per task 125).**
  No independent timer proof was found (task 118); the 120
  rebuild produces the timer proof. If the measured minutes
  differ, they replace the 31.
- **remediator 9999: stands, but the COMMAND is no longer
  NEVER.** Task 116 found the exact rebuild command in the
  README. The cost is UNMEASURED (the fix lane's rebuild
  duration is not recoverable — its log is 0 bytes), so
  9999/NEVER stands until a timed rebuild measures it. The
  live spare list still says `rebuild_cmd: NEVER` for
  remediator-build — STALE; task 130 reconciles it via
  `update_spare_list.sh`.
- **OQ-1: command FOUND at 122** (the factory worker's
  per-job target-dir command, proven from assignment.json +
  worker.py). Cost still 9999/NEVER — unmeasured; the
  spare list still says NEVER and task 130 reconciles it.
- **The 4 live benches: 9999/NEVER.** No rebuild command
  is known for any of them; the class means "do not free,
  do not attempt a rebuild" — the cost is the absence of a
  rebuild path, not a measured duration.

## Timing protocol (for any future measured rebuild)
1. Start timer: `START=$(date +%s)` + UTC ISO timestamp.
2. Execute the rebuild command.
3. End timer: `END=$(date +%s)`; minutes = `(END-START)/60`.
4. Record the ACTUAL minutes in the provenance record +
   this table (MEASURED + date + timer proof). Never copy
   another build's number.

## Executor note
The 120 executor's early version listed 31 min under
"Measured Costs" with category "Medium" and the wrong table
columns. Fixed: the class is HIGH (31 min ≥ 10, per the
spare list), the columns match task 124, and the 31 carries
its task-125 attribution with the timer-proof caveat.
