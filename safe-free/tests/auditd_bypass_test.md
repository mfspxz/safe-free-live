# Auditd Bypass Test: Raw RM Detection (task 076)

## Purpose

Verify that `auditd` logs file deletions performed via raw `rm`
(bypassing the `safe-free` wrapper), so unauthorized deletions are
traceable even when the safety toolchain is ignored.

## Result: BLOCKED (not faked)

`auditd` is unavailable in this VM: `auditctl` is NOT INSTALLED and
`auditd` is not running. `ausearch` cannot run. The driver recorded
`RESULT: BLOCKED` in SAFE_FREE_TESTS.md §076 with that evidence.
Per Spec C, an auditd task that cannot run fails closed and records
BLOCKED with evidence — it never fakes a pass.

## Intended procedure (when auditd is available)

1. Ensure `auditd` is running with the rules from
   `safe-free/auditd/50-safe-free.rules` loaded.
2. Create a dummy file in a protected test directory — NOT inside
   shared-target. Test dummies never go in the protected root.
3. Execute a raw `rm` on that file (bypassing safe-free).
4. Use `ausearch` to query the audit log for the `unlink` syscall
   on the dummy file.
5. Record the event ID and the uid responsible for the bypass.

## Expected result (when runnable)

`ausearch` returns a record showing the `unlink` syscall for the
dummy file, proving the kernel-level audit rules are active
regardless of the user-space tool used.
