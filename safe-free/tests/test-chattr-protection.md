# Test: chattr +i Protection and safe-free Integration (Task 109)

## The intended procedure (for a filesystem that supports chattr)
1. Create a dummy dir OUTSIDE shared-target (never pollute the
   protected root with test fixtures): `mkdir -p
   driver/logs/test-tmp/chattr-dummy`.
2. `sudo bash safe-free/fs-protect/chattr-protect.sh
   driver/logs/test-tmp/chattr-dummy` — sets +i.
3. Try to delete it (`rm -rf`) — must fail with "Operation not
   permitted". Try to move it (`mv`) — must fail the same way.
4. `sudo bash safe-free/fs-protect/chattr-unprotect.sh
   --window-id <id> driver/logs/test-tmp/chattr-dummy` — removes
   -i (note: --window-id is REQUIRED since task 108).
5. `bash safe-free/wrapper/safe-free --quarantine --confirm
   driver/logs/test-tmp/chattr-dummy` — quarantine now works
   (a <24h snapshot covering the dummy must exist first).

## Result on this VM (2026-11-20): BLOCKED
```text
chattr: Operation not permitted while setting flags on /tmp/safe-free-chattr-109
chattr +i unsupported on this filesystem
```
RESULT: BLOCKED. chattr is unsupported on this VM's
filesystem (proven at 086, 106, and here), so step 2 fails
and steps 3–5 cannot run. The procedure above is correct
for a supporting filesystem; on this box the test is
BLOCKED, not passed and not faked.

## Executor errors corrected
- The executor's doc put the dummy INSIDE shared-target
  (polluting the protected root), called the wrapper as
  `bash safe-free --quarantine` (no such path — the wrapper
  is at `safe-free/wrapper/safe-free`), and called unprotect
  without the required --window-id. All three fixed above.
- It presented the procedure as if it had run and passed,
  with no mention of the BLOCKED result. The result is now
  stated first.
