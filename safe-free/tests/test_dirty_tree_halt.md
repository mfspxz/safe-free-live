# Test: Dirty-Tree Halt Check (Task 135)

## Result: PASS — run live by the driver
- **With dummy file:** `git status --porcelain` shows
  `?? dirty-tree-test-dummy.txt` (+ the task's own doc) →
  HALT condition (non-empty status): **yes**.
- **After removal:** the dummy is gone → HALT condition:
  **no**. (The task's own doc remains untracked until
  commit — the test tracks the dummy, not the whole tree.)

## What this test actually checks
The HALT condition is `git status --porcelain` non-empty
in the programme repo (task 131's rule). The run-test
creates the dummy, checks the condition, removes the dummy,
checks again. It does NOT run resume-driver.sh — the
driver's own halt guard (run-tasks.sh) and resume-driver.sh
check 0 both implement the same condition, and the 139 test
exercises resume-driver.sh's version (dirty-tree FAIL on a
dirty tree, exit 1).

## Executor error corrected
The executor's doc described a resume-driver.sh test that
never ran ("run resume-driver.sh, it should print PASS and
exit 0") — impossible on this VM, where resume-driver.sh
can never exit 0 (auditd is not installed). Rewritten at
the 131–144 gate with the real procedure and results.
