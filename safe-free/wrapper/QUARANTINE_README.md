# Quarantine Management

`~/workspace/quarantine/` is the mandatory staging area before any
permanent deletion. No data is ever hard-deleted directly from
shared-target or the repo — everything passes through quarantine
first (Spec B, Step 5).

## Layout

The quarantine directory **is** the moved directory — its contents
are the original files directly, with no wrapper, no metadata file,
and no nested copy:

```text
~/workspace/quarantine/
└── <YYYYMMDD_HHMMSS>_<original-basename>_<short-sha>/
    └── <original contents, directly>
```

The id embeds the quarantine timestamp, the original basename, and
the first 8 hex chars of the tree hash (relative paths, so the hash
survives the move). Metadata does NOT live in the directory — it
lives in `DELETE_LEDGER.jsonl`: the QUARANTINE entry carries the
original path, `hash_before`/`hash_after`, timestamp, reason, and
the quarantine id.

## Time-To-Live (TTL) Policy

The TTL class comes from the spare-list entry for the original
path (`rebuild_cost_class`); unlisted paths default to 7d.

| Category | Duration | Meaning |
| :--- | :--- | :--- |
| LOW / unlisted | 7d | Default. Hard-delete allowed after 7 days. |
| HIGH | 30d | High rebuild cost. Hard-delete allowed after 30 days. |
| NEVER | never | Hard-delete denied always, no matter the age. |

Age is read from the timestamp embedded in the quarantine id.
Future timestamps are denied. A missing ledger entry for the id
is denied (fail-closed).

## Restoration Process

1. **Identify the quarantine id** in `DELETE_LEDGER.jsonl` or by
   browsing `~/workspace/quarantine/`.
2. **Move the data back.** The quarantine dir itself is the data:
   ```bash
   mv ~/workspace/quarantine/<quarantine-id> <original-path>
   ```
3. **Record the RESTORE** in the ledger. Until `append_ledger.py`
   lands (task 078), the append is inline in the canonical Spec D
   format (046 pattern — see the task-070 test for the working
   form). The target command once the tool exists:
   ```bash
   python3 safe-free/ledger/append_ledger.py \
     ~/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl \
     RESTORE <original-path> --quarantine-id <quarantine-id> \
     --reason "restored from quarantine"
   ```

## Hard-Deletion

Hard-deletion is performed ONLY by the `safe-free` wrapper
(`--hard-delete --from-quarantine <id>`), and only after, in order:

1. Spare-list verification passes.
2. TTL has expired for the id's cost class (see above).
3. Spare re-check on the ledger's original path — any overlap
   denies, including QUARANTINE_ONLY entries.
4. No bench references — no process with cwd, cmdline, or an open
   fd under the quarantine dir.
5. The six rm guards (non-empty, not `/`, directly under the
   quarantine root, exists, not a symlink, is a directory).
6. The single guarded `rm -rf`, verified gone afterwards, then a
   HARD_DELETE ledger entry (a ledger failure after a successful
   rm halts with the gap named loud — the bytes cannot come back).

Explicitly NOT part of the `--hard-delete` path: no snapshot check
(the snapshot gate lives in `do_quarantine` only) and no ledger
chain verification (`verify_ledger.py` lands at task 080). Do not
claim either here until the code does it.
