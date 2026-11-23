# Test: Snapshot and Restore Cycle (Task 099)

## Objective
Verify that `snapshot.sh` creates a valid snapshot and
`restore-from-snapshot.sh` reverts a directory to that state,
with hash verification proving the restore is byte-identical.

## Test procedure (driver/run-test.sh, case 099)
The snapshot root is a small test dir in `driver/logs/test-tmp`
— never the shared-target root:

```bash
R=driver/logs/test-tmp/snap-root-099; mkdir -p "$R"; echo x > "$R/f.txt"
H0=$(sha256sum "$R/f.txt" | cut -d' ' -f1)
bash safe-free/snapshot/snapshot.sh --window-id test-099 --root "$R"
echo modified > "$R/f.txt"
S=$(ls -dt ~/workspace/snapshots/*test-099* | head -1)
bash safe-free/snapshot/restore-from-snapshot.sh "$S" "$R"
H1=$(sha256sum "$R/f.txt" | cut -d' ' -f1)
[ "$H0" = "$H1" ]  # must match
```

## Result (2026-11-20)
`run-test 099: PASS` (third attempt — see below). The restore
printed `RESTORE-VERIFIED` and the file hash after restore
matched the pre-modification hash. Ledger seq 18 SNAPSHOT +
seq 19 RESTORE.

## Why the first two attempts failed
The 099 test calls `restore-from-snapshot.sh`, but that script
is task 102's deliverable — it did not exist when 099 ran, so
both driver attempts failed with exit 127 ("No such file or
directory") and the hash never matched. This is a work-order
ordering problem, not a snapshot problem: the snapshot itself
worked on both attempts (ledger seq 13 + 14).

Fix (orchestrator, at 099): `restore-from-snapshot.sh` was
built early — copy-over restore, sha256 verify of every
snapshot file against its restored copy, RESTORE ledger entry,
and a hard rule that restore never deletes (files in the
target that are not in the snapshot are left alone). Task 102
re-verifies it as its own deliverable.

Also fixed at 099: the 096/097 rewrite of `snapshot.sh` had
dropped the `--window-id` flag from the ledger append (seq 13's
`window_id` is empty). Restored; seq 15+ carry the window id.

## Executor errors corrected
The two executor docs described the right cycle but pointed
the test root at `~/workspace/test_root/` / `~/workspace/test-root`
(the real test uses `driver/logs/test-tmp/snap-root-099`) and
said nothing about the failure. Consolidated into this one doc.
