# Windowing and Snapshot Rules

## Rule: Snapshot Before Free
A "freeing window" (the period during which paths are moved to quarantine or hard-deleted) cannot be opened without a verified snapshot of the target root.

### Requirements
1. **Pre-requisite**: a snapshot of the target root must exist, taken within the last 24 hours, before any `--quarantine` or `--hard-delete` operation. The OPERATOR takes the snapshot (`snapshot.sh --window-id <id>`); the wrapper does NOT call snapshot.sh itself — it CHECKS for an existing snapshot and DENYs if none covers the path.
2. **Verification**: the wrapper verifies that a snapshot of the same root exists and was created within the last 24 hours (same-root match via the `.meta.json` sidecar, task 100).
3. **Logging**: Every snapshot must be associated with a `window_id`. This `window_id` must be logged via the `SNAPSHOT` action in the `DELETE_LEDGER.jsonl`.
4. **Failure State**: If no valid snapshot is found, the operation must be DENY'd with the message: `"Run snapshot.sh first"`. No snapshot = no window.

### Logic Flow
`Request Free` $\rightarrow$ `Operator runs snapshot.sh --window-id <id>` $\rightarrow$ `Wrapper verifies a <24h snapshot covers the path` $\rightarrow$ `Allow Freeing Operation` (or DENY with "Run snapshot.sh first").
