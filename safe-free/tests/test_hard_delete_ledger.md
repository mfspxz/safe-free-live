# Test: Hard Delete Ledger Entry (task 050)

## Objective
Verify that `--hard-delete --from-quarantine <id>` appends a
HARD_DELETE entry to DELETE_LEDGER.jsonl after the delete, in the
canonical Spec D format (same as 046's QUARANTINE entries), with
quarantine_id, hash_before (tree hash captured BEFORE the rm),
reason, window_id, and approver. hash_after is "" — the deleted
path has no after-state. The append is inline in the wrapper
(append_ledger.py does not exist until task 078); 078's tool MUST
compute entry_hash identically or the chain breaks at the seam.

## Test cases
1. **End-to-end with flags** (old UNKNOWN, TTL met, re-checks pass,
   --reason/--window-id/--approver given) -> EXPECT dir gone +
   HARD_DELETE entry with all fields correct + chain verifies
   (seq, prev_hash, entry_hash recomputed independently).
2. **Defaults** (no flags) -> EXPECT reason
   "hard-delete via safe-free", approver $USER (or "unknown").
3. **Ledger failure after delete** (LEDGER_FILE overridden to a
   nonexistent directory, do_hard_delete called directly) ->
   EXPECT the delete happens, the append fails, and the wrapper
   HALTs with the gap named loud (exit 1). The bytes are gone and
   cannot be rolled back — the HALT is the only honest outcome.
   (chmod does NOT simulate failure — running as uid 0 bypasses
   permission bits; the ledger-as-directory trick does NOT work
   here either, because check_ttl reads the ledger before the rm.)

## Test output (driver-appended)
