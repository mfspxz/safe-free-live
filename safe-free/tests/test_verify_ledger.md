# Test: verify_ledger.py (task 080)

## What the tool does

`safe-free/ledger/verify_ledger.py <ledger-file>` verifies the full
hash chain from line 1 to N. Prints `OK` and exits 0 when every
entry checks out, else prints `FAIL at <seq>: <reason>` and exits
1. Per entry it checks: seq runs 1..N with no gap; prev_hash
equals the previous entry's entry_hash (64 zeros for seq 1);
entry_hash equals the canonical hash of the entry minus
entry_hash — sha256 over json.dumps(..., sort_keys=True,
separators=(',', ':')).

The separators matter: the first version of this tool used
json.dumps with default separators and FAILED the good live ledger
at seq 1. A verifier that forgets the separators fails a good
ledger; the canonical format is defined in tasks 046/078.

## Test procedure (driver/run-test.sh, case 080)

Read-only against the LIVE ledger — no appends, no test entries
in the programme ledger:

```bash
python3 safe-free/ledger/verify_ledger.py \
  ~/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl
```

Expected: `OK`, exit 0. The live ledger has 3 entries (seq 1–2
QUARANTINE from tasks 057/070, seq 3 RESTORE from task 070), all
verified good.

## What this task does NOT test

Tampering is task 081's test (on a COPY of the ledger, never the
live file): change one char, verify = FAIL at that seq, restore
from snapshot/backup — never edit the ledger to hide the break.

Never append test entries to the live ledger. Test appends go to
`driver/logs/test-tmp/test-ledger.jsonl` (task 078's test ledger).
