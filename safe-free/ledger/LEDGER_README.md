# Safe-Free Delete Ledger

The `DELETE_LEDGER.jsonl` is the immutable record of all lifecycle events for files targeted for deletion. It provides a cryptographically chained audit trail to prove that no file was hard-deleted without passing through the safe-free pipeline.

## Ledger Structure
The ledger is a JSON-Lines (`.jsonl`) file where each line is a standalone JSON object.
Each entry contains (field names are exact — the hash covers them all):
- `ts`: UTC ISO timestamp of the entry.
- `seq`: Monotonically increasing sequence number (starts at 1, no gaps).
- `prev_hash`: The `entry_hash` of the preceding record (64 zeros for `seq: 1`).
- `entry_hash`: SHA-256 over the canonical JSON of the entry minus
  `entry_hash` itself (`sort_keys=True`, separators `(',', ':')`).
- `action`: The event type (one of the 11 in DELETE_LEDGER.schema.json:
  `QUARANTINE`, `HARD_DELETE`, `SPARE_DENY`, `SPARE_VERIFY_FAIL`,
  `GAP_DECLARED`, `SNAPSHOT`, `REBUILD`, `RESTORE`, `SPARE_LIST_ADD`,
  `SPARE_LIST_REMOVE`, `SPARE_LIST_UPGRADE_V2`).
- `path`: The absolute path of the affected object.
- `hash_before` / `hash_after`: tree hashes around a move/delete
  (`""` where there is no after-state, e.g. HARD_DELETE).
- `quarantine_id`: The unique ID used to track the object in
  `~/workspace/quarantine/` (required for QUARANTINE/HARD_DELETE).
- `reason`: Context for the action.
- `window_id`: The freeing window, when the entry belongs to one
  (`""` otherwise).
- `spare_list_sha`: sha256 of the spare list in force at the time.
- `actor_uid` / `actor_pid` / `actor_ppid` / `actor_cmd`: who/what
  wrote the entry.
- `approver`: present only on HARD_DELETE entries that carried one.

## How to Read and Monitor the Ledger

### 1. Real-time Monitoring
To watch the ledger as actions occur:
```bash
tail -f /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl
```

### 2. Integrity Verification
To verify that the ledger has not been tampered with (no deleted lines, no modified entries, no sequence gaps), use the verification script:
```bash
python3 safe-free/ledger/verify_ledger.py /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl
```
- **Output `OK`**: The chain is intact.
- **Output `FAIL at <seq>`**: The ledger is corrupted or tampered with at the specified sequence.

### 3. Cross-Checking with auditd
**Status 2026-11-20: auditd is NOT running on this VM** (auditctl
not installed; tasks 075/076/092 recorded BLOCKED, not faked).
The procedure below applies once auditd is live. The ledger
records *intent* and *safe-free logic*. The Linux Audit Daemon
(`auditd`) records the *actual system call*. To prove a deletion was authorized:
1. Find the `HARD_DELETE` entry in the ledger for the path.
2. Note the timestamp and the `quarantine_id`.
3. Use `ausearch` to find the corresponding `unlink` or `rmdir` syscall:
   ```bash
   ausearch -f /home/hatch/workspace/quarantine/<quarantine_id>
   ```
4. Match the audit event timestamp with the ledger entry timestamp.

## Proving a Safe-Free Deletion
To prove a file was deleted according to protocol, you must present three pieces of evidence:
1. **Ledger Entry**: A `QUARANTINE` entry followed eventually by a `HARD_DELETE` entry for the same `quarantine_id`.
2. **Chain Integrity**: A successful run of `verify_ledger.py` proving the `HARD_DELETE` entry is part of a valid hash chain.
3. **Kernel Evidence**: An `ausearch` log showing the file was deleted from the quarantine directory, not from the `shared-target` root.
