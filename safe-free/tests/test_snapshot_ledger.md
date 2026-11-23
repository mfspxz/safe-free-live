# Test: Wire Snapshot to Ledger

## Objective
Verify that running `snapshot.sh` creates a snapshot and appends a
`SNAPSHOT` entry to the `DELETE_LEDGER.jsonl` with the snapshot
name + path.

## Test procedure (driver/run-test.sh, case 089)
The snapshot root is a SMALL test dir in `driver/logs/test-tmp`
— never the shared-target root (a full copy of shared-target
would be hundreds of MB):

```bash
R=driver/logs/test-tmp/snap-root-089; mkdir -p "$R"; echo x > "$R/f.txt"
bash safe-free/snapshot/snapshot.sh --window-id test-089 --root "$R"
grep -q "SNAPSHOT" ~/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl
```

## Result (2026-11-20)
`run-test 089: PASS`. Snapshot created at
`~/workspace/snapshots/test-089`, ledger seq 9 SNAPSHOT with the
snapshot path in the `path` field and the window id in the reason.

## Gate fix (2026-11-20, task 071–095 gate)
The 089 run used the pre-fix script, which named snapshots by
bare window id (`test-089`) and did not pass `--window-id` to
the ledger append. Fixed at the gate:
- Snapshot name is now `safe-free-<ts>-<window-id>` (Spec E —
  the wrapper's snapshot gate only recognises `safe-free-*` dirs).
- The ledger append now passes `--window-id <id>` (seq 9's
  `window_id` is empty — the historical record stands).
- The ledger tool is called by absolute path (derived from the
  script's location) so the script works from any CWD.
- The old `test-089` fixture dir was removed after the gate
  re-verification (its ledger entry is the permanent record).

## Executor errors corrected
The original doc told the reader to `touch` a test file INSIDE
shared-target (polluting the protected root) and to run the
script with no `--root` (a full shared-target copy), and claimed
entries carry `ACTION: "SNAPSHOT"` (the field is `action`).
All three corrected above.
