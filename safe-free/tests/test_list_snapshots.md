# Test: list-snapshots.sh (Task 103)

## Description
Verify that `list-snapshots.sh` lists `safe-free-*` snapshot dirs, sorted newest-first by NAME (the name embeds the timestamp, which sorts lexicographically — mtimes lie under `cp -a`, which preserves the source dir's mtime), with date and size columns.

## Test procedure (orchestrator, 096–112 gate)
```bash
mkdir -p ~/workspace/snapshots/safe-free-20261120_120000-test-list-a \
         ~/workspace/snapshots/safe-free-20261120_130000-test-list-b \
         ~/workspace/snapshots/safe-free-20261120_110000-test-list-c
echo x > ~/workspace/snapshots/safe-free-20261120_120000-test-list-a/f.txt
bash safe-free/snapshot/list-snapshots.sh
# Expect, newest first: ..._130000-test-list-b, ..._120000-test-list-a, ..._110000-test-list-c
rm -rf ~/workspace/snapshots/safe-free-20261120_*-test-list-?
```

## Result (2026-11-20)
Order verified live at the gate (see below). The date column is parsed from the name, not from mtime.

## Executor errors corrected
- The executor's script sorted by MTIME (`find -printf %T@` + `sort -rn`) — wrong under cp-a, whose snapshots inherit the source mtime. Fixed to name sort at the gate.
- Its doc used fake snapshot names (`snap-old`, `snap-new`) and faked mtimes with `touch -d` — it tested the mtime sort, not the real naming. Replaced with real `safe-free-<ts>-<id>` names above.
