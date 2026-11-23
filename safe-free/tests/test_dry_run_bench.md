# Test: --dry-run on live bench dir (task 056)

## Objective
Verify that `--dry-run --list` on a live bench dir prints the
table AND denies: the path IS spare-listed (NEVER_FREE,
rebuild_cost 9999/NEVER), so the dry-run verdict is DENY.

## Target
`/home/hatch/workspace/organelle/factory/shared-target/fed-tools`
— one of the four live-bench dirs in SPARE_LIST.json
(kind `live_bench`, protection NEVER_FREE, owner `bench`).
No dummy directory is created for this test: the real bench dir
is the subject, and nothing is written into shared-target.

## What happened in this task
The executor rewrote the wrapper so the dry-run printed
`ALLOW: Path is in the signed spare list.` and exited 0 for
spare-listed paths — exactly backwards. That rewrite was
discarded; the wrapper was restored byte-identical from HEAD.
The 053 dry-run DENY fix already handles this case correctly:
`do_dry_run_list()` spare-checks every listed path and returns
1 on overlap, and the --dry-run CLI case turns that into exit 1.
No wrapper change was needed for 056 — only the test doc and
the live verification.

## Execution (driver run-test.sh case 056)
```bash
bash safe-free/wrapper/safe-free --dry-run --list \
  /home/hatch/workspace/organelle/factory/shared-target/fed-tools
```

## Expected result
- Table printed (316M, 9999, NEVER, NEVER, Spare_Check YES).
- Output contains DENY.
- Exit code 1.

## Test output (driver-appended)
