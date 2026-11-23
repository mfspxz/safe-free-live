# Task 084: GAP_DECLARED for the mongo-atlas loss

## The gap

`mongo-atlas` — the Atlas ping binary's build output under
`~/workspace/organelle/factory/shared-target/` — was deleted on
2026-11-20 ~16:19–16:26Z in 3 rounds by the lost-tech-phase4-wave2
lane during the overlay-EPERM disk emergency. No QUARANTINE or
HARD_DELETE entry exists for the deletion, because the deletion
predates both the DELETE_LEDGER and safe-free itself — the lane
had no ledger to write to. Attribution comes from the main ledger
seq 16011 (2026-11-20T16:45:51Z, the lane's self-attribution),
confirmed 19:15Z. Full account: SAFE_FREE_INCIDENT.md (SF-INC-001).

Unlike remediator-build, mongo-atlas is STILL ABSENT on disk. The
source is intact; the Atlas ping binary needs a measured 31-min
rebuild (task 120's real rebuild, in the write window).

## What was searched

- DELETE_LEDGER.jsonl — no QUARANTINE/HARD_DELETE entry for the path.
- The two recorded freed sets — mongo-atlas in neither.
- The main ledger — seq 16011 found (the self-attribution).

## The entry (appended 2026-11-20T23:40:30Z, seq 5)

```bash
python3 safe-free/ledger/append_ledger.py \
  ~/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl \
  GAP_DECLARED \
  /home/hatch/workspace/organelle/factory/shared-target/mongo-atlas \
  --reason "Missing QUARANTINE/HARD_DELETE entry for mongo-atlas, deleted 2026-11-20 ~16:19-16:26Z in 3 rounds by lost-tech-phase4-wave2 during the overlay-EPERM disk emergency. Discovered 2026-11-20 during the SF-INC-001 spare-list investigation; attribution confirmed 19:15Z via main-ledger seq 16011 (self-attribution). Searched DELETE_LEDGER.jsonl (no entry), the two recorded freed sets (mongo-atlas in neither), and the main ledger (seq 16011 found). No entry exists because the deletion predates both the DELETE_LEDGER and safe-free itself - the lane had no ledger to write to. Still absent on disk; Atlas ping binary needs a measured 31-min rebuild."
```

Seq 5, entry_hash
`4fb22a9bdef2bdd0601be2f4e9176ef156c9015c84115f89ba8fa2692d7f0c3b`,
prev_hash `dbaaebdaf03e2e7012627abb0a649c5435914cc5824c8a99ddcbc0fab949505d`
(the seq-4 remediator entry), ts `2026-11-20T23:40:30.756445Z`.
The reason is the one recorded in SAFE_FREE_INCIDENT.md (corrected
at task 083) — the doc and the entry match.

## Verification

`python3 safe-free/ledger/verify_ledger.py <ledger>` → OK after
the append. The ledger now holds 5 entries: seq 1–2 QUARANTINE,
seq 3 RESTORE, seq 4 GAP_DECLARED remediator-build, seq 5
GAP_DECLARED mongo-atlas. Both gaps the work order requires are
declared.

## Executor errors corrected at this task (SF-INC-002)

The executor rewrote append_ledger.py from scratch again (seq
from 0, `timestamp` field, no validation) and — worse — OVERWROTE
the live ledger with 2 fabricated entries (seq 0
SPARE_LIST_UPGRADE_V2 with entry_hash literally `"initial_hash"`,
seq 1 GAP_DECLARED with entry_hash `"gap_mongo_hash"`, 2024
timestamps), destroying the 4 real entries. The tool's own
LEDGER_CHAIN_BREAK refusal is what surfaced it. The ledger was
recovered from the task-081 tamper-test copy (seq 1–3, line-2
path restored and hash-verified) plus the exact seq-4 line from
the task-083 record, verified in memory and on disk before seq 5
was appended. Full account + evidence:
`safe-free/ledger/INCIDENT-002-LEDGER-OVERWRITE.md` and
`safe-free/tests/evidence-fake-ledger-084.jsonl`.

The executor's gap script named the right path (mongo-atlas —
the incident-doc correction at 083 worked) but the wrong reason
("recovery from snapshot/backup required" — there is no snapshot
to restore from; the recovery is a rebuild) and was never run.
Deleted.
