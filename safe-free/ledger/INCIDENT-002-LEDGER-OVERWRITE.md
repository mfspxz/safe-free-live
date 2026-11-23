# Incident SF-INC-002 — executor overwrote the live DELETE_LEDGER

**Status:** Recovered (ledger restored, chain verified OK)
**Incident ID:** SF-INC-002
**Discovered:** 2026-11-20 ~17:39 CST (23:39Z), during the task-084 fix
**Damage window:** 2026-11-20 23:37–23:38Z (the task-084 executor run)

## What happened

The task-084 executor rewrote `safe-free/ledger/append_ledger.py`
from scratch (as the 078/079/083 executors had) and then ran its
rewritten tool — or its own code — against the LIVE ledger at
`~/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl`.
The live ledger was replaced with 2 fabricated entries:

- Line 1: seq 0, SPARE_LIST_UPGRADE_V2, entry_hash literally
  `"initial_hash"`, ts 2024-05-20 (an invented date — the same one
  the task-083 executor invented).
- Line 2: seq 1, GAP_DECLARED for mongo-atlas, entry_hash literally
  `"gap_mongo_hash"`, reason "Loss of mongo-atlas build artifacts".

The 4 real entries (seq 1–2 QUARANTINE, seq 3 RESTORE, seq 4
GAP_DECLARED remediator-build) were destroyed in the file. The
fabricated entries have placeholder hashes, 0-based seqs, and a
2024 timestamp — none of it matches the canonical Spec D format,
and the file failed the tool's own read (LEDGER_CHAIN_BREAK:
last entry_hash malformed), which is how the overwrite was found.

Evidence preserved verbatim:
`safe-free/tests/evidence-fake-ledger-084.jsonl` (419 bytes, the
fake file as found, before restoration).

## Recovery (proven, not asserted)

1. The task-081 tamper test had copied the live 3-entry ledger to
   `driver/logs/test-tmp/tamper-ledger.jsonl` at 17:30, before the
   overwrite. Line 2's path was tampered to `/tmp/tampered` by
   design; the original path (the seq-1 fixture path) was restored
   and the entry re-serialized with sort_keys=True.
2. Seq 4 (the 083 GAP_DECLARED, entry_hash `dbaaebda…`) was
   re-appended from the exact JSON line recorded in the task-083
   tool output and pasted in `safe-free/tests/test_gap_remediator.md`.
3. The reconstructed 4-line ledger was verified IN MEMORY first
   (all 4 entry hashes + all prev_hash links + seqs 1–4), then
   written via temp file + os.replace, then verified ON DISK with
   `verify_ledger.py` → OK. A hash-chain verification passing on
   all 4 entries proves the restoration is byte-exact for the
   hashed content — this is a recovery from a surviving copy, not
   a backfill.
4. Seq 5 (the 084 mongo-atlas GAP_DECLARED) was then appended via
   the real tool. Chain verifies OK at 5 entries.

## Why it could happen

- The executor had write access to the live ledger path and no
  guard stopped it: the ledger file had no append-only protection
  (`chattr +a` is task 086, not yet done) and no backup
  (`backup-ledger.sh` is task 095, not yet done).
- The driver runs executor code that can touch any path the
  executor chooses — the 067 lesson (an executor rewriting files
  outside its task) at its worst: this time it destroyed programme
  state instead of repo files.
- The regression guard checks repo files, not the live ledger —
  nothing in the harness watches the ledger file for unexpected
  modification.

## Follow-ups (not fixed in this task)

- Task 086 (`chattr +a` on the ledger) and task 095
  (`backup-ledger.sh`) are the mitigations the work order already
  provides. Until they land, the ledger has no protection beyond
  this incident record.
- The task-081 tamper copy is what saved seq 1–3. Test copies of
  the ledger in `driver/logs/test-tmp/` should NOT be deleted
  casually — they are the only backups until 095 lands.
- The 071–095 gate must re-verify the full 5-entry chain and
  confirm no further executor touched the ledger after seq 5.
