# Test: Verify Live Bench Directory Protection (Task 112)

## Objective
Verify whether the live bench dirs are `+i` (immutable) right
now — or document why not.

## Test procedure (driver/run-test.sh, case 112)
Run `lsattr -d` on each `live_bench` entry from SPARE_LIST.json:
fed-tools, losttech-w2-j1-bench, losttech-w4-j2, losttech-w6-bench.

## Result (2026-11-20): BLOCKED, documented
`lsattr` output (verbatim from the driver test):
```text
---------------------- /home/hatch/workspace/organelle/factory/shared-target/fed-tools
---------------------- /home/hatch/workspace/organelle/factory/shared-target/losttech-w2-j1-bench
---------------------- /home/hatch/workspace/organelle/factory/shared-target/losttech-w4-j2
---------------------- /home/hatch/workspace/organelle/factory/shared-target/losttech-w6-bench
```
No `i` flag on any of the four dirs. RESULT: BLOCKED.

## Why not +i — the real reason
chattr is UNSUPPORTED on this VM's filesystem. Proven twice:
task 086 (`chattr +a` on a test file → "Operation not
permitted") and task 106 (chattr-protect.sh fails loudly at
the first `chattr +i` on fed-tools with the same error). The
attributes cannot be set here at all — this is a filesystem
limitation, not a "build in progress" situation (the driver's
canned wording says "builds may be live"; the blocking fact is
the filesystem). The protection scripts are correct for a
filesystem that supports chattr; on this box the spare list
and ledger are protected by the wrapper's gates and the
ledger's hash chain, not by filesystem attributes.

## Executor errors corrected
- The 112 executor rewrote BOTH chattr scripts from scratch
  (protect 95→22 lines, unprotect 138 lines gutted), dropping
  the +a ledger handling, the spare-list reading, and all
  ledger logging. The guard caught it via the 106 check.
  Both restored byte-identical from HEAD.
- Its doc told the reader to `rm -rf` a protected dir and to
  run unprotect and verify deletion is possible — none of
  which was done or is doable here (no dir is +i). Replaced
  with the real procedure and result above.
- Task 107 had no commit (its check already passed against
  the 106 version, so the driver had nothing to commit). The
  +i semantics are now also documented at the call site in
  chattr-protect.sh, committed as task 107.
