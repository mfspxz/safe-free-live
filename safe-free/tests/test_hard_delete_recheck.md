# Test: Hard Delete Phase-2 Re-checks (task 048)

## Objective
Verify that `--hard-delete --from-quarantine <id>` re-checks, after
the TTL gate (047) and before any delete (049-050):
1. The original path does not overlap any spare entry NOW (it may
   have been spare-listed after quarantine). Any overlap DENYs —
   including QUARANTINE_ONLY entries: a listed path stays protected
   until removed from the list via SPARE_LIST_REMOVE.
2. No running bench job references the quarantine dir: no process
   with cwd inside it, cmdline mentioning it, or an open fd under
   it. Implemented as a /proc scan (no lsof/fuser dependency).
   The executor's first version grepped a nonexistent
   `~/workspace/bench-jobs/` directory — a vacuous check; the /proc
   scan is the real one.
Either re-check failing DENYs. Both verdicts are printed (the
re-check log). Task 048 performs NO delete.

## Fixtures
Old quarantine dirs under ~/workspace/quarantine/ with backdated id
timestamps, plus matching QUARANTINE ledger entries in the canonical
Spec D format. Bench refs are live background processes (sleep 60,
killed after each case): a subshell with cwd inside the dir, a shell
holding an open fd on a file in the dir, a shell whose cmdline
carries the dir path.

## Test cases
1. **Clean (old UNKNOWN, TTL met, no refs)** -> EXPECT pass to placeholder.
2. **Spare overlap (HIGH mongo-atlas path, 41d, TTL met)** -> EXPECT DENY (re-check failed — overlaps spare entry).
3. **cwd ref** -> EXPECT DENY (process has cwd inside).
4. **fd ref** -> EXPECT DENY (process has open file under).
5. **cmdline ref** -> EXPECT DENY (process cmdline references).
6. **Same dir, refs gone** -> EXPECT pass to placeholder.

## Test output (driver-appended)
