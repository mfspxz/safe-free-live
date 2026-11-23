# Write Window Checklist

This checklist must be followed strictly and in the specified order when transitioning from a read-only state back to a write-enabled state.

## Sequence of Operations

1.  **Snapshot**: Execute `bash safe-free/snapshot/snapshot.sh --window-id <id>` to ensure a recovery point exists before any writes occur.
2.  **Auditd Check**: Run `bash safe-free/auditd/check-auditd.sh` to verify that system auditing is active and rules are loaded.
3.  **Spare Verify**: Run `bash safe-free/dirty-tree/fetch-spare.sh` to ensure the current spare list is authentic and signed.
4.  **Ledger Verify**: Run `python3 safe-free/ledger/verify_ledger.py <ledger-file>` to ensure the deletion history is intact and hash-chained.
5.  **Quarantine Dir Check**: Verify that `~/workspace/quarantine/` is accessible and on the correct btrfs filesystem for atomic moves.
6.  **Rebuild Mongo-Atlas**: Rebuild the Mongo-Atlas components. 
    - Estimated Cost: 31 minutes.
7.  **Rebuild Remediator**: Rebuild the Remediator components.
8.  **Verify Spare Paths**: Perform a final check to verify that all paths listed in the signed `SPARE_LIST.json` actually exist on disk.

## Verification
Completion of this checklist should be logged in `safe-free/dirty-tree/WRITE_WINDOW_LOG.md`.

## Pre-Rebuild Verification (Task 138)

Before ANY rebuild (steps 6–7 above), verify all three —
in this order. If ANY fails, **HALT**. Do NOT rebuild.
Fail-closed.

1. **Verify Spare List**: Run
   `bash safe-free/dirty-tree/fetch-spare.sh` — must exit 0
   ("fetched and verified").
2. **Verify Ledger Chain**: Run
   `python3 safe-free/ledger/verify_ledger.py
   ~/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl`
   — must print OK, exit 0.
3. **Verify Auditd**: Run
   `bash safe-free/auditd/check-auditd.sh` — must exit 0.
   (Auditd is NOT installed on this VM — the check
   currently reports BLOCKED, not OK. Until auditd runs,
   this step HALTs every rebuild. That is the fail-closed
   posture, not a bug to work around.)

On HALT: do NOT proceed with the rebuild, do NOT attempt to
bypass these checks, and report the failure in
`SAFE_FREE_INCIDENT.md`. Once all three PASS: perform the
rebuild with the approved toolchain, record provenance with
`record_provenance.py`, and update the ledger with the
REBUILD action.

## Executor note (138 repair)
The 138 executor rewrote this file from scratch, dropping
the entire 137 ordered sequence. The 137 version was
restored byte-identical from HEAD and the 138 section
appended. The executor's 138 content itself was sound (the
three checks + HALT) and is preserved above, with the
auditd-not-installed reality added (its version assumed
the auditd check can pass here — it cannot, see task 075).

## Write-Window Mirror Rule (Task 140)

The mirror into the driver repo WAITS on the write window
deliberately. There is no spare-list mirror in the driver
repo today, and none is created to "fix" a halt.

**DO NOT commit spare list into driver repo to "fix" halt. Use worktree / fetch.**

The driver fetches the signed list at runtime via
`fetch-spare.sh` (task 133) and verifies it before use. If
the driver halts on a dirty tree, the fix is to commit the
driver's own work — never to copy the spare list into the
repo. (Task 132 picked fetch; worktree remains an allowed
alternative, never used so far.)

## Executor note (140 repair)
The 140 executor rewrote this file from scratch (54→21
lines), dropping the 137 sequence and the 138 section. The
HEAD version was restored byte-identical and the 140
section appended. Its bold line is preserved verbatim above.
