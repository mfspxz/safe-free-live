# Test: safe-free Snapshot Gate (Task 100)

## The rule
`--quarantine` and `--hard-delete` both require a snapshot from
the last 24h that COVERS the path — the snapshot's recorded root
(from its `.meta.json` sidecar, written by `snapshot.sh`) must
be the path itself or an ancestor of it. Otherwise:
`DENY: Run snapshot.sh first (no snapshot from the last 24h for
this root)`, exit 1.

The check is same-root, not any-snapshot: a snapshot of another
root does not count, and a snapshot dir with no sidecar does not
count (the old empty fixture dirs from tasks 057/087 would fail
this check). The snapshot itself must still exist.

## Test procedure (orchestrator, 2026-11-20)
All three cases use a SAME-FS dummy
(`driver/logs/test-tmp/safe-free-test-100` — a /tmp dummy would
DENY at the same-fs gate even with a valid snapshot, so it
cannot prove the ALLOW path):

1. **No snapshot** (snapshots dir empty) →
   `DENY: Run snapshot.sh first ...`, exit 1.
2. **Wrong-root snapshot** (snapshot of
   `driver/logs/test-tmp/other-root-100`, sidecar root
   canonicalized to the absolute path) → same DENY, exit 1.
   Proves the check is same-root, not any-snapshot.
3. **Right-root snapshot** (snapshot of `driver/logs/test-tmp`,
   passed as a RELATIVE `--root` — the sidecar records the
   canonicalized absolute path) → quarantine SUCCEEDS, exit 0,
   ledger seq 24 QUARANTINE. The dummy stays quarantined as a
   test fixture.

Driver test (`run-test.sh`, case 100): `run-test 100: DENY`
(the /tmp dummy DENYs at the snapshot gate, which runs before
the same-fs check in `do_quarantine`).

## Hard-delete gate (wired, not live-tested)
The snapshot check is wired into the `--hard-delete` path after
the TTL check and the ledger lookup, before the spare re-check.
A live DENY on that path needs an EXPIRED quarantine (TTL 7d+)
— none exists yet, so the hard-delete side is verified by code
inspection + the shared function (which the quarantine path
exercises live). The first real hard-delete test will exercise
it end to end.

## Executor errors corrected
- The executor rewrote the wrapper from scratch (85+/758−),
  dropping --help and everything else; the guard caught it via
  the 037 check. Restored byte-identical from HEAD; the 100
  work is a surgical edit (new `snapshot_check`, one call in
  `do_quarantine`, one in `--hard-delete`).
- Its recorded DENY verdict was a false pass: the gutted
  wrapper printed a usage error and the test grepped the word
  "snapshot" in the usage text. Re-run against the fixed
  wrapper: genuine DENY.
- Its doc's Test Case 2 was false twice over: `snapshot.sh`
  with no `--root` snapshots all of shared-target (huge), and
  a /tmp file can never quarantine (same-fs gate). Its Test
  Case 3 (fake old dir) is meaningless under the sidecar check.
  All three replaced with the real procedures above.
- Bug found by testing: `snapshot.sh` recorded a RELATIVE
  `--root` literally in the sidecar, so the same-root check
  DENY'd a covered path. `snapshot.sh` now canonicalizes the
  root with `realpath` before snapshotting.
