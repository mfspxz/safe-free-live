# Test: Pre-Rebuild Integrity Check (resume-driver.sh, Task 139)

## Result: PASS — run live by the orchestrator
- **Forced fail** (`SAFE_FREE_FORCE_FAIL=1`): all four checks
  FAIL, `RESULT: FAIL`, exit 1. (run-test 139 PASS.)
- **Normal run** (dirty tree, auditd not installed):
  dirty-tree FAIL, auditd FAIL, spare-list PASS, ledger
  PASS, `RESULT: FAIL`, exit 1. Fail-closed, as designed.

## What the script checks (all four, always)
0. **dirty-tree** — `git status --porcelain` in the repo root
   must be empty (task 131: resume-driver.sh must perform
   this check before any operation).
1. **auditd** — `check-auditd.sh` must exit 0. (Auditd is NOT
   installed on this VM, so this FAILs here — the 142 test
   records BLOCKED on it.)
2. **spare-list** — `verify_spare_list.py` on the live list
   (or SAFE_FREE_SPARE_LIST) must ALLOW.
3. **ledger** — `verify_ledger.py` on the live ledger must
   print OK.
All four checks always run and all four results always print,
even when an early one fails — the 142 BLOCKED path needs the
"auditd" line in the output.

## Test cases (procedures)
- **Case 1, all green:** valid list + valid ledger + auditd
  running + clean tree → all PASS, exit 0. NOT achievable on
  this VM (auditd is not installed).
- **Case 2, ledger corruption:** change one byte in a COPY of
  the ledger, point the verifier at the copy → ledger FAIL.
  NEVER tamper the live ledger (the 081 test's rule).
- **Case 3, spare tampering:** modify the list without
  re-signing → spare-list FAIL. (The 143 test does this to
  the .sha256 file and restores it.)
- **Case 4, forced fail:** `SAFE_FREE_FORCE_FAIL=1` → all
  FAIL, exit 1. (Run live, above.)

## Executor notes (139 repair)
The 138 executor built this script early and it was real
(three checks, force-fail, override, fail-closed) — but it
lacked the dirty-tree halt check the 139 text requires and
used relative paths (repo-root-only). Added the dirty-tree
check as check 0 + REPO_ROOT-derived absolute paths. The
doc's Case 2 told the reader to modify the LIVE ledger —
fixed to a copy.
