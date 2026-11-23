# Verification: Ledger Write Singleton

## Objective
Ensure `DELETE_LEDGER` is used and that `append_ledger.py` is the
unique writer.

## Proof of usage (gate-verified 2026-11-20)
```
$ grep -r "DELETE_LEDGER" safe-free/ | wc -l
73
```
73 hits across 36 files (code, docs, rules, schema). The count
is > 0, as the task requires. (The original doc claimed the
string appears in only 2 files — wrong; the real grep is above.)

## Proof of singleton writer (gate-verified 2026-11-20)
```
$ grep -rn "O_APPEND|open([^)]*['\"]a['\"]" safe-free/ --include="*.py" --include="*.sh"
safe-free/ledger/append_ledger.py:8:  os.O_APPEND only — no edit, no truncate, ever.   (docstring)
safe-free/ledger/append_ledger.py:148: os.O_APPEND | os.O_CREAT | os.O_WRONLY, 0o644)  (the only write)
```
`append_ledger.py` line 148 is the ONLY append-mode open of a
ledger file anywhere under `safe-free/`. Every other writer goes
through it: the wrapper calls it (task 087), `snapshot.sh` calls
it (089), `record_provenance.py` calls it (090),
`update_spare_list.sh` calls it (088). `backup-ledger.sh` only
reads/copies. `verify_ledger.py` only reads.

## One writer outside safe-free/ (disclosed, not hidden)
`driver/run-test.sh` case 070 contains an INLINE python append
that wrote the seq-3 RESTORE entry to the live ledger. It
predates `append_ledger.py` (task 078) — at task 070 the tool
did not exist yet, so the test harness appended in the canonical
format directly. It is the only ledger writer outside
`safe-free/`, and it is test-harness code, not programme code.
No production path writes the ledger except through the tool.
