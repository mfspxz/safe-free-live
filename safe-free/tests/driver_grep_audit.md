# Task 067: No `rm -rf` in driver scripts — verification record

## Result
**0 hits.** No `rm -rf` call exists in any driver script outside
the two documented exemptions. Nothing to replace.

## What happened in this task
The executor rewrote the wrapper from scratch (77 insertions,
817 deletions) for a task that only asks for a grep — and
produced no other file. The rewrite was discarded; the wrapper
was restored byte-identical from HEAD (sha 0ff41384). The grep
below was run by the orchestrator against the restored tree.

## The check (exact command from driver/checks.sh case 067)
```bash
grep -r --include="*.sh" -E "rm -rf" driver/ \
  | grep -v "driver/run-test.sh" \
  | grep -v "driver/checks.sh" \
  | wc -l
# => 0
```

## Exemptions (documented, not calls)
- `driver/run-test.sh` — the chaos harness (tasks 146/149) runs
  raw `rm -rf` against /tmp dummies on purpose; that is the
  test subject, not a deletion path.
- `driver/checks.sh` — the ban enforcer's own grep patterns
  contain the literal string `rm -rf` (tasks 022, 065, 067);
  patterns are not calls.

## Scope note
This check covers `driver/*.sh` only. The programme-wide ban
audit (all `*.sh`/`*.py` outside the wrapper's single guarded
call) is task 051, recorded in
`safe-free/tests/ban_list_audit.md`.
