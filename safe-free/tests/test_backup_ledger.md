# Test: backup-ledger.sh

## Description
Verify that `backup-ledger.sh` copies the LIVE ledger to
`~/workspace/ledger-backup/` and validates the SHA256 hash of
the copy against the original.

## Test procedure (driver/run-test.sh, case 094)
```bash
bash safe-free/ledger/backup-ledger.sh
# newest backup in ~/workspace/ledger-backup/ must exist and
# sha256sum of the backup must equal sha256sum of the live ledger
```

## Result (2026-11-20)
`run-test 094: PASS`. Backup created:
`~/workspace/ledger-backup/DELETE_LEDGER_20261120_180056.jsonl`
(11,419 bytes), hash `4654d5d6…` matches the live ledger.

## Separate-volume note (honest)
The task says "daily backup to separate volume". There is NO
separate volume on this VM — `df` shows a single 150G volume,
and `~/workspace/ledger-backup/` is on it. The script therefore
backs up to same-disk `~/workspace/ledger-backup/` (which still
protects against accidental deletion/corruption of the live
file, the SF-INC-002 failure mode) and the off-box copy is the
R2 cold backup of the programme. A true separate-volume backup
needs a volume that does not exist here; do not claim otherwise.

## Executor errors corrected
The original doc told the reader to "create a dummy
DELETE_LEDGER.jsonl in the shared-target root" — following that
literally would overwrite or confuse the live ledger. The real
test runs against the live ledger, as above.
