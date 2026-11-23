# Verification: No rm -rf in CI/cron/Makefile/justfile (task 068)

## Scope

The exact paths the task-068 check greps, at the repo root:

- `Makefile`
- `justfile`
- `.github/` (workflows)
- `cron.d/`

Command (driver/checks.sh, case 068):

```bash
grep -r -E "rm -rf|git clean -fdx|docker system prune|docker builder prune" \
  Makefile justfile .github cron.d 2>/dev/null | wc -l
# must be 0
```

## Result

**0 banned delete calls — vacuously.** None of the four searched
paths exist in this repo at all (verified by `find` for
`Makefile`/`makefile`/`justfile`/`Justfile`/`.github/workflows/*`/
`crontab*`: no hits). There is no CI config, no cron config, no
Makefile and no justfile to contain a banned call. The count is 0
because there is nothing to grep, and this doc says so instead of
claiming a search over files that do not exist.

Related real coverage (not this task's scope, stated for the record):
tasks 051 and 067 grep the live code — `driver/` and the wrapper —
for banned deletes and found 0 outside the two documented exemptions
(run-test.sh's chaos harness against /tmp dummies; checks.sh's own
pattern literals).
