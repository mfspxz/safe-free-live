# Write Window Log

This log tracks the opening and closing of "Write Windows"
during which the `shared-target` directory is unlocked for
modification. Fill a row for the next window when it opens
(task 144); no window has opened yet.

## Window Rules
1. A window must be opened via a recorded entry here before
   any changes are made.
2. Every window must start with a snapshot.
3. Every window must end with a ledger verification and a
   snapshot.
4. Hard deletes are strictly forbidden inside the window;
   freeing goes through `safe-free --quarantine` only, and
   hard-delete happens from quarantine after TTL, never
   directly from shared-target.

## Log Entries

| window_id | Opened At | Closed At | Snapshot Name | Spare List SHA | Ledger Seq (Start -> End) | Rebuilds Done | Deletes Done (Must be 0) |
|------------|-----------|-----------|----------------|----------------|---------------------------|----------------|--------------------------|
| WW-001     |           |           |                |                |                           |                |                          |
| WW-002     |           |           |                |                |                           |                |                          |
| WW-003     |           |           |                |                |                           |                |                          |
| WW-004     |           |           |                |                |                           |                |                          |
| WW-005     |           |           |                |                |                           |                |                          |

## Executor error corrected
The 144 version's rule 4 said deletes must be "queued via
`safe-free --quarantine`" — quarantine is the move itself,
not a queue, and the TTL-gated hard-delete path was left
unclear. Reworded at the 131–144 gate. The "Test output
(driver-appended)" footer was also removed — this is a log
template, not a test doc.
