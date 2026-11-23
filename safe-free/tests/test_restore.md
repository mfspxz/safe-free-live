# Test: restore from quarantine (task 070)

Restore the task-057 quarantine dummy and prove the bytes and the ledger
both survive the round trip.

## Fixture

- Dummy: `driver/logs/test-tmp/safe-free-test-001/proof.txt`, content
  `quarantine-test` + newline, sha256
  `93d894c015725dfb02f6171724d71913dadbf75f9baf82f0adb6f4928d7e8b0a`.
- The dummy lives in `driver/logs/test-tmp/` because the 045 same-fs gate
  refuses cross-filesystem quarantine: `/tmp` is tmpfs, `~/workspace/`
  is the home fs. Never create test dummies inside shared-target.
- Quarantine: `safe-free --quarantine --confirm` (snapshot fixture first,
  removed after). Quarantine id
  `20261120_165646_safe-free-test-001_2457fd46` (re-created for this
  task: attempt 1's restore consumed the 057 fixture, attempt 2's
  cleanup deleted the restored copy — see harness fixes below).

## Procedure (driver/run-test.sh, case 070)

1. Find the quarantine dir: newest `$QUAR/*safe-free-test-001*`.
2. Hash `proof.txt` in quarantine (H0).
3. `mv` the quarantine dir to `/tmp/safe-free-test-001-restored`.
4. Hash `proof.txt` after restore — must equal H0.
5. Append a RESTORE entry to `DELETE_LEDGER.jsonl` — inline, in the
   canonical Spec D format (046 pattern): `append_ledger.py` does not
   exist until task 078, and the restore really happened, so the entry
   is a real programme record, not a fixture. Task 078's tool must
   compute `entry_hash` identically or the chain breaks at the seam.

## Result

- `run-test 070: PASS` (2026-11-20). Hash before = hash after =
  `93d894c0…`. Ledger seq 3, RESTORE.
- Chain verified independently: seq 1 QUARANTINE (057), seq 2
  QUARANTINE (fixture re-create), seq 3 RESTORE — all entry hashes
  and prev_hash links OK.

## Harness fixes made in this task

- `$OUT` truncated at case start (the block-append accumulated stale
  output across attempts).
- `H0="UNSET"` initialized: attempt 2 crashed with `H0: unbound
  variable` (set -u) when the quarantine dir was already gone.
- No-quarantine-dir now fails honestly instead of deleting the previous
  attempt's restored copy with `rm -rf $R`.
- The RESTORE ledger append is inline canonical-format python (see
  procedure step 5), replacing the call to the not-yet-existing
  `append_ledger.py` that failed attempt 1.
