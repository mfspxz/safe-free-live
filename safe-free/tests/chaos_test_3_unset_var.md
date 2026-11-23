# Chaos Test 3: Unset Variable Protection (Task 148)

## Result: PASS — run live by the driver
```
$ bash -c 'set -u; bash safe-free/wrapper/safe-free --quarantine "$UNSET_VAR_XYZ"'
bash: line 1: UNSET_VAR_XYZ: unbound variable
exit=127
```
The unset var DENYs via `set -u` — the caller's shell
aborts expanding `$UNSET_VAR_XYZ` before the wrapper ever
runs. No filesystem operation happens.

## Where the DENY lives
In the CALLER's shell, not in the wrapper. The wrapper
itself handles unset env vars safely (`${VAR:-default}`
everywhere — an unset SAFE_FREE_SPARE_LIST falls back to
the live list, no unbound error). The two layers are
complementary: `set -u` catches unset vars at the call
site; the wrapper's 052 check catches empty vars that
arrive as arguments (task 147).

## Executor error corrected
The executor's doc described unsetting SAFE_FREE_SPARE_LIST
and expecting a set -u failure INSIDE the wrapper — wrong
mechanism twice over (the wrapper defaults that var, and
the real test expands an unset var in the caller's shell).
Rewritten at the final gate with the real procedure and
results.
