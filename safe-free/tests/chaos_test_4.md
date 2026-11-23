# Chaos Test 4: Raw `rm` Bypass Detection (Task 149)

## Result: BLOCKED — run live by the driver
```
raw rm exit=0
ledger seq 43
auditd unavailable — ausearch cannot show the bypass; GAP_DECLARED appended.
```
The dummy was `/tmp/safe-free-chaos-149` (NOT in
shared-target — the bypass test never touches real spare
paths). Raw `rm -rf` deleted it (exit 0 — nothing stops a
raw rm of a /tmp dummy). The GAP_DECLARED entry landed as
ledger **seq 43** (path /tmp/safe-free-chaos-149, reason
"chaos test 149: raw-rm bypass of a dummy, discovered by
test").

## What is proven / not proven
- PROVEN: the GAP_DECLARED machinery works — a deletion
  with no ledger entry gets declared, never backfilled
  (task 082's protocol).
- NOT PROVEN: bypass DETECTION via auditd. Auditd is not
  installed on this VM, so ausearch cannot show the unlink.
  The gap was discovered by the TEST, not by auditd. The
  task's claim ("this proves bypass is detectable") does
  NOT hold here until auditd runs — the 149 verdict is
  honestly BLOCKED, and the incident stays OPEN on exactly
  this point (task 150).

## Executor errors corrected
The executor's doc claimed auditd was running, ausearch
showed the unlink, and the gap reason was "Detected raw rm
bypass via auditd" — all false. It also put the dummy in
the shared-target root (the real dummy was in /tmp).
Rewritten at the final gate with the real procedure,
results, and the detection gap stated plainly.
