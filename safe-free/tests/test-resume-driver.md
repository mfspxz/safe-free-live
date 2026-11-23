# Test: Resume Driver Integrity Check (Task 142)

## Result: BLOCKED — run live by the driver
```
--- Safe-Free Pre-Rebuild Integrity Check ---
dirty-tree: FAIL
auditd: FAIL
spare-list: PASS
ledger: PASS
RESULT: FAIL - Integrity check failed. HALTING rebuild.
exit=1
```
**BLOCKED, not faked.** Two of the four checks cannot pass
on this VM today: the tree is dirty during a driver run
(the task's own deliverables are uncommitted) and auditd is
not installed (task 075). The two checks that CAN pass —
spare-list and ledger — both PASS. The 142 check accepts
PASS-or-BLOCKED for exactly this reason.

## What a real PASS needs
A clean tree (commit everything first), auditd installed
with 50-safe-free.rules loaded, a valid signed spare list,
and an intact ledger chain. Until auditd runs, the resume
gate HALTs every rebuild — the fail-closed posture.

## Executor error corrected
The executor's doc described only the clean-state PASS
procedure and never mentioned the BLOCKED result. Rewritten
at the 131–144 gate with the real output and the reason.
