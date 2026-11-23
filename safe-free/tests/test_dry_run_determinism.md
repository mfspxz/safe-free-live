# Test: Dry-Run Determinism (task 063)

## Objective
Verify that running `safe-free --dry-run --list` twice on the same
input produces byte-identical output. The dry-run table contains no
timestamp, so the comparison is an exact diff, not a
timestamp-tolerant one.

## What happened in this task
The executor rewrote the wrapper from scratch (100 insertions,
827 deletions), dropping --verify-spare-list and most other
commands. Its own test passed against the gutted wrapper, but the
regression guard caught the 037 failure. The wrapper was restored
byte-identical from HEAD; no wrapper change was needed for 063 —
the committed dry-run is already deterministic. The executor's doc
was also wrong (told the reader to create a dummy file inside the
protected shared-target tree; used the nonexistent
`--dry-run --quarantine` flag combination; named output fields
that don't exist) — replaced with this one.

## Execution (driver run-test.sh case 063)
```bash
D=/tmp/safe-free-test-003
mkdir -p "$D"; echo x > "$D/proof.txt"
bash safe-free/wrapper/safe-free --dry-run --list "$D" > dry1.txt 2>&1
bash safe-free/wrapper/safe-free --dry-run --list "$D" > dry2.txt 2>&1
diff -q dry1.txt dry2.txt
```
The dummy lives in /tmp: the dry-run is read-only (the
same-filesystem gate lives in do_quarantine, not in the dry-run),
so the location doesn't matter here. Nothing is written into
shared-target.

## Expected result
- `diff -q` reports the outputs identical.
- The table (Path, Size, Cost_Min, Cost_Class, Rebuild_Cmd,
  Spare_Check) is the same on both runs.

## Test output (driver-appended)
