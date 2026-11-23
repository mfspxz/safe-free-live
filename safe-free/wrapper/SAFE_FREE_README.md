# safe-free Wrapper Usage

The `safe-free` tool is the ONLY authorized interface for removing files from the shared-target. Direct use of `rm`, `unlink`, or `find -delete` is strictly prohibited and monitored by auditd.

**NEVER use rm -rf directly. ALWAYS use safe-free. If you used rm, file incident + GAP_DECLARED.**

## The Safe-Free Workflow

All deletions must follow this three-step sequence to ensure provenance and recoverability.

### 1. Verify (Spare List Check)
Before attempting to remove a path, verify the spare list itself is intact and the path is not a protected spare.
```bash
safe-free --verify-spare-list
```
*   **Action:** Checks the signed `SPARE_LIST.json` (sha256 + Ed25519 signature).
*   **Requirement:** Must print `ALLOW` before proceeding. A failed verification means the list is treated as empty and ALL frees are denied (fail-closed).

### 2. Dry-Run (Impact Analysis)
Perform a dry-run to see the path's size, rebuild cost, and spare status before anything moves.
```bash
safe-free --dry-run --list /path/to/target
```
*   **Action:** Prints the cost table for the path (size, rebuild cost, rebuild command, spare check) and denies with `DENY` if the path overlaps a spare-listed entry.
*   **Requirement:** The table must show `Spare_Check NO` for the path to be quarantinable at all. A `DENY` here means stop — the path is protected.

### 3. Quarantine (Atomic Move)
Move the target to the quarantine directory.
```bash
safe-free --quarantine --confirm /path/to/target
```
*   **Action:** Re-verifies the spare list, checks for a snapshot from the last 24 hours, verifies the source and quarantine are on the same filesystem (atomic `mv`), moves the target to `~/workspace/quarantine/`, and appends a `QUARANTINE` entry to the `DELETE_LEDGER.jsonl`.
*   **Note:** `--confirm` is required — without it the wrapper prints the dry-run table and denies. This is NOT a hard delete. Files remain in quarantine until the TTL expires and a final re-check is performed.

## Hard Delete (Phase 2, from quarantine only)
```bash
safe-free --hard-delete --from-quarantine <quarantine-id>
```
*   **TTL gate:** 7 days by default, 30 days for HIGH-cost entries, NEVER for NEVER-cost entries. Before the TTL, the wrapper denies.
*   **Re-checks:** the original path is re-checked against the spare list and the quarantine dir is checked for live bench references before the guarded delete runs.
*   **Ledger:** a `HARD_DELETE` entry is appended with the quarantine id, hash before, reason, and approver.

## Critical Constraints
- **No Hard Deletes except from quarantine:** nothing is ever deleted in place. Every delete goes through quarantine first, then the TTL gate, then the re-checks.
- **Snapshot Required:** The wrapper will `DENY` any quarantine request if no snapshot of the root has been taken within the last 24 hours.
- **Ledgering:** Every action is hash-chained in `DELETE_LEDGER.jsonl`. A broken chain means the ledger was tampered with — verify it with `verify_ledger.py` (task 080) and declare a gap, never backfill.
- **No `--force` flag exists:** there is no way to override a spare DENY or a TTL DENY from the command line. HIGH-cost frees need a `--manual-approval <ticket>` and a human confirmation.

## Safety Aliases (interactive shells only)

`safe-free/wrapper/safe-free-alias.sh` can be sourced in `.bashrc` or a shell profile. It aliases `rm` to fail with a warning (`Use safe-free, not rm`), guarded to interactive shells only (`[[ $- == *i* ]]`). Scripts are NOT covered by the alias and must call `safe-free` explicitly for any deletion — a bare `rm` in a script is a ban-list violation (task 051), not something the alias saves you from.
