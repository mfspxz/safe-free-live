# Test: append_ledger.py (task 078)

## What the tool does

`safe-free/ledger/append_ledger.py` appends one entry to a
DELETE_LEDGER.jsonl in the canonical Spec D format (task 046):
entry_hash = sha256 over
json.dumps(entry-minus-entry_hash, sort_keys=True,
separators=(',', ':')); the written line is
json.dumps(entry, sort_keys=True). seq = last seq + 1 (genesis 1).
Appends with os.O_APPEND only — no edit, no truncate, ever.

Fail-closed: unknown action, missing --quarantine-id on
QUARANTINE/HARD_DELETE, malformed spare sha, corrupt last line, or
a missing spare list all exit nonzero WITHOUT appending.

## Test procedure (driver/run-test.sh, case 078)

Test ledger: `driver/logs/test-tmp/test-ledger.jsonl` (fresh each
run — NOT /tmp, NOT the live ledger). The spare sha passed is the
real sha of the live SPARE_LIST.json:

```bash
SSHA=$(sha256sum "$SHARED/SPARE_LIST.json" | cut -d' ' -f1)
python3 safe-free/ledger/append_ledger.py "$L" QUARANTINE /tmp/dummy-1 --spare-list-sha "$SSHA" --quarantine-id test-q-1
python3 safe-free/ledger/append_ledger.py "$L" QUARANTINE /tmp/dummy-2 --spare-list-sha "$SSHA" --quarantine-id test-q-2
python3 safe-free/ledger/append_ledger.py "$L" SPARE_DENY /tmp/dummy-3 --spare-list-sha "$SSHA"
```

QUARANTINE calls carry --quarantine-id because the tool requires
it for QUARANTINE and HARD_DELETE (schema rule). The spare sha is
passed explicitly because the test ledger has no SPARE_LIST.json
sitting next to it (the tool's fallback reads the sibling file).

## Verification

Chain verify is INLINE (046 pattern): verify_ledger.py is task
080's tool and does not exist yet. The inline check recomputes
every entry_hash, checks every prev_hash link, and checks the seqs
run 1, 2, 3 with no gap. It prints OK on success.

- 3 lines exist, seqs 1, 2, 3 (genesis is 1, NOT 0).
- prev_hash of line N equals entry_hash of line N-1.
- prev_hash of line 1 is 64 zeros.

## Seam check (run by the orchestrator, not the driver test)

The tool's format must match the wrapper's inline appends and the
task-070 inline RESTORE append, or the chain breaks at the seam.
Verified by copying the live DELETE_LEDGER.jsonl to a temp file,
appending one entry via this tool, and verifying the full chain on
the copy — the live ledger is never touched by a test append.
Result recorded in the task-078 commit.
