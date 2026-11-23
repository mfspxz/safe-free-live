# Test: restore-from-snapshot.sh (Task 102)

## The tool
`safe-free/snapshot/restore-from-snapshot.sh <snapshot-dir>
<target-root>` — copy-over restore with sha256 verification of
every snapshot file against its restored copy, and a RESTORE
ledger entry on success. Restore never deletes: files in the
target that are not in the snapshot are left alone. The
snapshot dir must live under `~/workspace/snapshots/`.

Built early at task 099 (the 099 test needed it); this task
re-verifies it as its own deliverable.

## Test procedure (driver/run-test.sh, case 102)
```bash
R=driver/logs/test-tmp/snap-root-102; mkdir -p "$R"; echo "restore-test" > "$R/f.txt"
bash safe-free/snapshot/snapshot.sh --window-id test-102 --root "$R"
S=$(ls -dt ~/workspace/snapshots/*test-102*/ | head -1)   # dirs only — see below
echo "changed" > "$R/f.txt"
bash safe-free/snapshot/restore-from-snapshot.sh "$S" "$R"
grep -q "restore-test" "$R/f.txt"   # must match
```

## Result (2026-11-20)
`run-test 102: PASS` (third attempt — see below). Ledger seq 27
SNAPSHOT + seq 28 RESTORE. Chain verifies OK.

## Why the first two attempts failed
The run-test glob `ls -dt ~/workspace/snapshots/*test-102*`
matched the `.meta.json` sidecar (task 100's design) as well as
the snapshot dir — and the sidecar is NEWER (written after the
copy), so `head -1` picked the sidecar. The restore script
correctly DENY'd ("not a directory"). Fix (orchestrator, at
102): the harness globs in cases 099 and 102 now end in `/`
(`*test-099*/`, `*test-102*/`), matching directories only.
The restore script itself was correct and unchanged.

## Executor errors corrected
- One executor doc told the reader to HAND-CRAFT a fake
  snapshot (`mkdir snap-001`, echo content into it) instead of
  running `snapshot.sh`. Deleted — a fabricated snapshot proves
  nothing about the real tool.
- The surviving doc used `~/workspace/test-restore-target/`
  as the test root; the real test uses
  `driver/logs/test-tmp/snap-root-102`. Corrected above.
