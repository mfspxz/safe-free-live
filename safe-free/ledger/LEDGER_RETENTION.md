# Ledger Retention and Storage Policy

## 1. Storage Location
The `DELETE_LEDGER.jsonl` must reside on a separate physical or logical volume from the protected build artifacts (`shared-target`). This prevents a single volume failure or catastrophic filesystem corruption from erasing both the build assets and the audit trail of their deletion/quarantine.

**Primary Path:** `/home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl`
*(Note: While logically under the shared-target root for driver access, the underlying mount point must be a distinct separate volume/partition from the build directories to satisfy the isolation requirement.)*

## 2. Backup Policy
To ensure the ledger's integrity and availability, the following backup regime is enforced:
- **Frequency:** Daily.
- **Mechanism:** Handled by `bash safe-free/ledger/backup-ledger.sh`.
- **Backup Destination:** `~/workspace/ledger-backup/`
- **Verification:** Every backup operation must perform a hash verification to ensure the copied ledger is not corrupted.

## 3. Retention Rules
- **Immutability:** The ledger is append-only. No entry may be edited or deleted.
- **Persistence:** Ledger entries must persist for the lifetime of the project.
- **Auditability:** The hash-chain (seq, prev_hash, entry_hash) ensures that any gap or modification is detectable via `python3 safe-free/ledger/verify_ledger.py`.
- **Filesystem Protection:** Where supported by the filesystem (e.g., ext4, xfs), the ledger file must be marked with the append-only attribute using `chattr +a`. This prevents truncation or modification of existing entries even by the root user, without explicitly removing the attribute first.

## 4. Isolation Requirements
- **No Co-location:** The ledger must never be stored in the same directory as the build outputs it tracks.
- **No Shared Fate:** The backup destination must be on a different storage medium or remote mount from the primary ledger to prevent simultaneous loss.

## 5. Verification of Append-Only Attribute
To verify the `chattr +a` protection — on a COPY of the ledger,
never the live file (appending a test line to the live ledger
would corrupt the hash chain):
1. Copy the ledger: `cp /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl /tmp/ledger-attr-test.jsonl`
2. Apply attribute: `sudo chattr +a /tmp/ledger-attr-test.jsonl`
3. Test append (Should succeed): `echo '{"test": "append"}' >> /tmp/ledger-attr-test.jsonl`
4. Test truncate (Should fail): `> /tmp/ledger-attr-test.jsonl`
5. Delete the copy when done.

(Corrected at task 093: the original steps applied the test to
the live ledger. Task 086's own test recorded BLOCKED — chattr
is not available on this VM's filesystem — so the live ledger
was never actually touched by this test.)

## 6. File Permissions (task 093)
- **Mode:** `640` (`-rw-r-----`) — owner read/write, group read,
  no world access of any kind (no world-read, no world-write).
- **Owner:** `root`.
- **Group:** `root`. The task names owner "root / builder", but no
  `builder` user or group exists on this box (checked 2026-11-20
  with `getent group builder` / `getent passwd builder` — both
  empty), so the group is root until a builder account is created;
  when one exists, `chgrp builder` the ledger and re-verify.
- **Set:** 2026-11-20T23:59Z via `chown root:root` + `chmod 640`
  (run as root; no sudo needed on this box). Verified with
  `ls -l` (`-rw-r----- 1 root root`) and `stat` (mode=640).
  The chain still verifies OK after the change.
- **Note:** the ledger was mode `600` before this task (an
  artifact of the SF-INC-002 restore, which wrote it via a
  mkstemp file). 640 is the specified mode: the group-read bit
  exists so a future builder account can read the audit trail
  without write access.

## Test output (driver-appended)
