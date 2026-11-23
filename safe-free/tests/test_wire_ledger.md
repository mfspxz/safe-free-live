# Task 087: Wire safe-free to the ledger

## What changed

`append_ledger.py` (task 078) is now the single ledger writer.
The wrapper's two inline-python append functions are gone:

- `ledger_append_quarantine()` — was inline python since task 046,
  now calls the tool with QUARANTINE + --reason/--quarantine-id/
  --hash-before/--hash-after/--window-id/--spare-list-sha.
- `ledger_append_hard_delete()` — was inline python since task 050,
  now calls the tool with HARD_DELETE + --reason/--quarantine-id/
  --hash-before/--window-id/--approver/--spare-list-sha
  (hash_after defaults to "" — the deleted path has no after-state).

The SPARE_DENY path already called the tool (since task 078 landed).
`ledger_original_path()` still reads the ledger directly (read-only,
no write — it is a lookup, not a writer). No other code in the
wrapper writes to DELETE_LEDGER.jsonl.

Behavior notes: actor_cmd in entries is now the tool invocation
itself (more informative than the old fixed label); actor_pid/ppid
are the tool process and the wrapper — true provenance for the
process that wrote the entry. Failure semantics unchanged: a
ledger failure in do_quarantine still rolls the mv back, and a
ledger failure after a hard delete still HALTs with the gap named.

## Test procedure (driver/run-test.sh, case 087)

Same-fs dummy (the 057 lesson — /tmp is tmpfs and the 045 gate
refuses cross-fs quarantine) + a fresh snapshot fixture dir (the
wrapper DENYs --quarantine with no snapshot <24h old):

```bash
D=driver/logs/test-tmp/safe-free-test-087
mkdir -p "$D"; echo x > "$D/proof.txt"
bash safe-free/wrapper/safe-free --quarantine --confirm "$D"
```

Then grep the LIVE ledger for the dummy's path. Expected: a
QUARANTINE entry with the dummy's path and the quarantine_id the
wrapper generated.

## Result (2026-11-20T23:48Z)

`run-test 087: PASS`. The quarantine wrote ledger seq 6:

- action QUARANTINE, path `.../driver/logs/test-tmp/safe-free-test-087`
- quarantine_id `20261120_174812_safe-free-test-087_889afb33`
  (matches the quarantine dir name exactly)
- hash_before == hash_after (`889afb33…` — the mv preserved content)
- actor_cmd is the tool invocation
- `verify_ledger.py` → OK at 6 entries

The quarantined dummy stays in `~/workspace/quarantine/` as a
test fixture (same as the 057 fixture did before task 070
consumed it).

## Executor errors corrected at this task

- The executor rewrote the wrapper from scratch (919 lines
  changed, 839 deleted) for a wiring task — its stub broke
  --confirm parsing (`mv: unrecognized option '--confirm'`).
  Restored byte-identical from HEAD; the wiring is a surgical
  edit of the two functions, nothing else.
- It rewrote append_ledger.py from scratch too. Restored
  byte-identical from HEAD.
- Its two docs told the reader to create the dummy INSIDE
  shared-target (never — dummies live in driver/logs/test-tmp),
  omitted --confirm, used a wrong snapshot name (`test-snap`
  doesn't match `safe-free-*`), and told the reader to run
  `--hard-delete <quarantine_path>` — wrong CLI (it's
  `--hard-delete --from-quarantine <id>`) and the TTL gate would
  DENY it anyway. Both deleted.
