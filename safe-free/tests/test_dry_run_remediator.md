# Test: --dry-run on remediator build dir (task 053)

## Objective
Verify that `--dry-run --list` on the remediator build dir prints
the table AND denies: the path IS spare-listed (NEVER_FREE,
rebuild_cost 9999/NEVER), so the dry-run verdict is DENY.

## Facts (the executor's first draft had these backwards)
- Path: `/home/hatch/workspace/organelle/factory/shared-target/remediator-build`
  (not `remediator/build/` — that path does not exist).
- The path IS in SPARE_LIST.json (NEVER_FREE). The DENY comes from
  the overlap, not from absence.
- No SPARE_DENY ledger entry is written by a dry-run: the dry-run
  is read-only. (The --quarantine gate writes SPARE_DENY, and only
  once append_ledger.py exists at 071+.)

## What the wrapper does (task 053 fix)
Before this task the dry-run printed the table (Spare_Check=YES,
class NEVER) and exited 0 in silence — the table identified the
protection but the verdict was missing. Now `do_dry_run_list()`
checks every listed path with `spare_check()` (the same overlap
rule as the --quarantine gate) and, if any overlaps, prints
`DENY: Path(s) overlap spare entries: ...` and RETURNS 1. The
--dry-run CLI case turns that into exit 1. The --quarantine case
ignores the return (`|| true`) — its own gates already decided,
and a QUARANTINE_ONLY path legitimately reaches the table there.

## Execution (driver run-test.sh case 053)
```bash
bash safe-free/wrapper/safe-free --dry-run --list \
  /home/hatch/workspace/organelle/factory/shared-target/remediator-build
```

## Expected result
- Table printed (445M, 9999, NEVER, NEVER, Spare_Check YES).
- Output contains DENY.
- Exit code 1.

## Test output (driver-appended)
