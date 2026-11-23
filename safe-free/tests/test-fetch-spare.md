# Test: fetch-spare.sh Mirror Verification (Task 136)

## Result: PASS — run live by the orchestrator
- Fetch: `fetched and verified: .../SPARE_LIST.json (sha
  1f97ad634136ab2e)`, exit 0.
- Repo status before fetch == status after fetch (the fetch
  added no files). The tree was dirty with the task's own
  deliverables (SAFE_FREE_TESTS.md, run-test.sh, this doc)
  — the fetch added nothing to it.
- `sha256sum -c`: `SPARE_LIST.json: OK`.
- `pl wsign op=verify`: `wsign verify OK`.

## Harness bug fixed (136 repair)
The original run-test case required `git status --porcelain`
to be EMPTY — impossible while the task's own deliverables
are uncommitted, so it failed twice on a working fetch. The
case now compares status before vs after the fetch (the
fetch must add nothing) + requires fetch exit 0 + sha OK +
wsign verify OK. It also truncates $OUT at start (the retry
had accumulated both attempts' output).

## Executor notes
The executor left two duplicate procedure stubs
(test-fetch-spare.md + test-task-136.md); the second is
deleted, this one rewritten with the real results. Neither
pasted a fake outcome.
