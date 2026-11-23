# Test: Quarantine Dummy Directory (task 057)

**Scenario**: Attempt to quarantine a dummy directory that is NOT in the spare list, using the `--confirm` flag.

**Location note (task 057 fix):** the task text says
`/tmp/safe-free-test-001`, but /tmp is tmpfs and the wrapper's
045 same-filesystem gate correctly refuses a cross-filesystem
quarantine (mv would be a non-atomic copy — the 044 live test
proved the copy path dies mid-way on this box). The dummy
therefore lives in `driver/logs/test-tmp/safe-free-test-001`
(same filesystem as ~/workspace/quarantine). The task's intent
— non-spare dir moves to quarantine + ledger entry + source
gone, hash-identical — is preserved; only the dummy's location
changes. The quarantine dir name keeps the `safe-free-test-001`
basename, so task 070's restore test still finds it.

**Pre-conditions**:
1. Dummy directory exists: `mkdir -p /tmp/safe-free-test-001`
2. A recent snapshot of the root exists (required by wrapper).
   The wrapper's snapshot_check DENYs --quarantine with no
   `safe-free-*` dir <24h old in ~/workspace/snapshots/, and
   snapshot.sh doesn't exist until task 096 — so run-test.sh
   case 057 creates a fresh fixture snapshot dir before the
   quarantine and removes it right after (name + mtime are what
   the gate checks; no fake snapshot lingers). This was the
   057 halt: the first two driver runs DENY'd on the missing
   snapshot, not on the quarantine itself.
3. `~/workspace/quarantine/` exists (the wrapper mkdirs it).

**Execution Steps**:
1. Create dummy directory.
2. Run `safe-free --quarantine /tmp/safe-free-test-001 --confirm`.
3. Verify directory moved to `~/workspace/quarantine/`.
4. Verify `DELETE_LEDGER.jsonl` contains a `QUARANTINE` entry for the path.
5. Verify `/tmp/safe-free-test-001` no longer exists.
6. Verify the file hash is identical before and after the move.

Note: the quarantined dir stays in ~/workspace/quarantine/ —
task 070's restore test restores from it. Do not clean it up
after this test.

## Test output (driver-appended)
