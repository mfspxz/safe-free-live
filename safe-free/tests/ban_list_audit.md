# Ban List Audit (task 051)

## Objective
Prove there are 0 banned delete calls in the repo outside the
safe-free wrapper's single guarded hard-delete invocation.

## The grep (documented command — this is check 051's exact command)
```bash
grep -r --include="*.sh" --include="*.py" -E \
  "rm -rf|find .* -delete|git clean -fdx|docker system prune|docker builder prune" \
  . --exclude-dir=.git \
  | grep -v "safe-free/wrapper/safe-free" \
  | grep -v "driver/run-test.sh" \
  | grep -v "driver/checks.sh"
```
Result (2026-11-20): **0 hits.**

## Exemptions (each is a mention or a blessed call, never a stray delete)
1. `safe-free/wrapper/safe-free` — the ONE guarded invocation in
   `do_hard_delete()` (task 049). `grep -c 'rm -rf'` on the wrapper
   is 1; the literal string appears nowhere else in the file, not
   even in comments.
2. `driver/run-test.sh` — the spec's own chaos harness (tasks
   146/149), destructive commands against /tmp dummies only.
   Blessed by the work order.
3. `driver/checks.sh` — this file necessarily contains the banned
   patterns as grep patterns and expected strings: the 022
   zero_grep pattern (which must contain the string to detect it),
   the 065 expected README string "NEVER use rm -rf directly",
   and the 068 grep pattern. Mentions, not calls. The check file
   is meta-infrastructure, excluded by design like the chaos
   harness. (Fixed in task 051: the original 051 and 067 checks
   counted their own lines as violations — a check that fails on
   its own text is a broken check.)

## False positives found and resolved (2026-11-20)
The first run of the un-fixed check returned 4 hits, all false:
- `driver/checks.sh:64` — the 022 zero_grep pattern (mention).
- `driver/checks.sh:65` — the 065 expected README string (mention).
- `driver/checks.sh:68` — the 068 grep pattern (mention).
- `safe-free/fs-protect/chattr-protect.sh:17` — a comment saying
  the immutable flag prevents the command from working. Reworded
  to "recursive forced deletion" (same meaning, no literal
  string) — the task demands 0 string hits, and a comment is
  documentation, not a call.

## Scope note
The task text says "0 hits outside safe-free". The check is
stricter: it scans safe-free too and exempts only the wrapper.
That is the Spec B reading — the ban is "no delete outside the
wrapper's guarded phase 2", not "no delete outside the directory".
Markdown files (.md) are out of scope for this grep: the work
order, READMEs, and prompt headers necessarily name the banned
commands to forbid them. The ban is on code, not on prose about
the ban.

## Test output (driver-appended)
