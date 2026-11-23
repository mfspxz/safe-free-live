# Test: Empty Variable Expansion (HN Bug, task 052)

## Objective
Verify that an empty/unset path variable DENYs explicitly — never
expands to `/` or `/*`, never proceeds. This is the HN empty-var bug
(`rm -rf $BUILD_DIR/` becoming `rm -rf /`).

## What the wrapper does
The --quarantine case has an explicit empty-path DENY, added in
task 052, before the spare-list verify and before canonicalize:
`DENY: Empty path — refusing to quarantine (unset/empty var)`,
exit 1. Before this fix the `${Q_PATH:?}` expansion aborted with
the cryptic bash error "Q_PATH: path required" — safe (nothing
proceeded), but not a DENY verdict. The wrapper must SAY deny.
The same class is guarded in `do_hard_delete()` (task 049:
`test -n` HALT) and in `do_quarantine()` (existence HALT).

## Naming note
The task text says BUILD_DIR / TARGET var, but the wrapper has no
BUILD_DIR or TARGET_DIR variable — its path vars are Q_PATH
(quarantine) and QUARANTINE_PATH (hard-delete). The test exercises
the empty-path class through --quarantine with an empty TARGET,
which is the driver's run-test.sh case 052:
```bash
bash -c 'set -u; TARGET=""; bash safe-free/wrapper/safe-free --quarantine "$TARGET" 2>&1'
```
(A truly UNSET var in the caller's shell aborts the caller under
`set -u` before the wrapper runs — the empty-string case is the
one the wrapper itself must catch, and it does.)

## Expected result
- Exit code 1.
- Output contains DENY.
- Nothing is moved, deleted, or listed at `/`.

## Test output (driver-appended)
