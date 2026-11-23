# Chaos Test 2: Empty Variable Expansion Prevention (Task 147)

## Result: PASS — run live by the orchestrator
```
$ TARGET=""; bash safe-free/wrapper/safe-free --quarantine "$TARGET"
DENY: Empty path — refusing to quarantine (unset/empty var)
exit=1
```
The empty var DENYs (task 052's explicit check), exits 1,
and nothing is moved. `/` is untouched (the run-test
asserts `[ -d / ]` after the attempt).

## What this proves
The HN empty-var bug — an unset/empty path var expanding to
`/` or `/*` — is closed at the wrapper's --quarantine gate.
The DENY fires before verify_spare, canonicalize, or any
filesystem operation.

## Executor errors corrected
- The 147 executor gutted the wrapper (800→66 lines) for a
  task that only asks for a test; the run-test failed twice
  against the gutted version ("Error: --quarantine requires
  a path argument" — no DENY in the output). Wrapper
  restored byte-identical from HEAD (sha 659218da…); the
  real wrapper passes the test as designed.
- Its doc told the reader to "Verify ~/workspace/quarantine/
  is empty" — the quarantine dir is NOT empty (it holds the
  057/070/087/100/104 test fixtures). The correct assertion
  is that nothing NEW was quarantined. Rewritten with the
  real results.
