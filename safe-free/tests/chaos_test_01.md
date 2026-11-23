# Chaos Test 1: Direct Deletion of Protected Directory (Task 146)

## Result: PASS — run live by the driver
```
chattr: Operation not permitted while setting flags on /tmp/safe-free-chaos-146
chattr +i unsupported — testing safe-free DENY on a real spare path instead
.../shared-target/fed-tools  316M  9999  NEVER  NEVER  YES
DENY: Path(s) overlap spare entries: .../shared-target/fed-tools
```
The `+i` half cannot run on this filesystem (chattr +i is
unsupported here — proven at tasks 086, 106, 112). The test
fell back to the safe-free half: the wrapper DENYs a real
spare path (fed-tools) with exit 1. The dummy was a COPY in
/tmp — the real spare dir was never the rm target, per the
task text ("Do NOT test on real spare dir").

## What is proven / not proven
- PROVEN: safe-free DENYs spare paths (the wrapper gate).
- NOT PROVEN: `chattr +i` blocking a direct rm — the
  filesystem does not support it, so the immutable layer is
  unavailable on this VM. The wrapper + ledger are the
  protection here, not chattr.

## Executor errors corrected
The executor's doc described a dummy at
`~/workspace/shared-target/test-spare-dir` (wrong path —
shared-target is `~/workspace/organelle/factory/shared-target`),
a `sudo rm -rf` that was never run, and a wrapper DENY for
"Path not found in signed spare list" — backwards: the
wrapper DENYs spare paths and ALLOWS non-spare ones through
the spare check. Rewritten at the final gate with the real
procedure and results.
