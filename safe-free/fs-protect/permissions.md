# File System Protection Permissions

## chattr Attributes Used

### Immutable (+i)
Applied to:
- Live bench dirs — every `live_bench` entry in `SPARE_LIST.json`
  (currently fed-tools, losttech-w2-j1-bench, losttech-w4-j2,
  losttech-w6-bench; the scripts read the list, so the set stays
  current without edits).
- `SPARE_LIST.json` itself.

**Effect:** The file or directory cannot be modified, deleted, renamed, or linked to. Even root cannot modify it until the attribute is removed with `chattr -i`.

### Append-Only (+a)
Applied to:
- `DELETE_LEDGER.jsonl` — and ONLY the ledger.

**Effect:** The file can be opened for writing only in append mode. Existing data cannot be overwritten, truncated, or deleted. This is what makes the audit trail append-only at the filesystem level.

**Why the ledger is +a, never +i:** an immutable ledger could never take another entry — safe-free would be bricked the moment the attribute was set. +a is the only attribute that protects the history while allowing the future.

## User and Group Ownership (UID/GID Protection)

### Status on this VM: NO UID SEPARATION EXISTS
Everything in this workspace runs as root (UID 0). There is no
`builder` user, no `hatch-builder` user, and no freeing user —
`getent passwd builder` returns nothing, and `id` reports
`uid=0(root)`. The UID-separation design below is a DESIGN for
a multi-user host, not a live fact on this box. (The 110
executor invented UID 1001 `hatch-builder` / UID 1000 `hatch`
and an `ls -ld` of a directory that does not exist. That
fabrication is replaced here with the real output.)

Real `ls -ld` proof (2026-11-20, 096–112 gate):
```text
drwxrwx--- 1 root root 66 Nov 20 10:29 .../shared-target/fed-tools
-rw-r----- 1 root root 31905 Nov 20 18:28 .../shared-target/DELETE_LEDGER.jsonl
```
Both are owned by root:root. Root can delete anything, so UID
separation protects NOTHING here — the protection on this box
is the wrapper's gates + the ledger's hash chain, not
ownership.

### The design (for a multi-user host)
- **Builder UID**: owns the build directories under
  shared-target; the builder is the only writer.
- **Freeing UID**: a DIFFERENT user, runs safe-free. It must
  NOT own the build dirs and must NOT have write permission
  on their parent dirs, so it cannot delete builder-owned
  files outside the safe-free path (which runs as root via
  sudo for the quarantine mv).
- To implement: create the two users, `chown` the build dirs
  to the builder, set parent dirs `r-x` for the freeing user,
  and verify with `ls -ld`. None of this is done on this VM.

## Usage
- **Protect**: `sudo bash safe-free/fs-protect/chattr-protect.sh` (standard set) or `sudo bash safe-free/fs-protect/chattr-protect.sh /path/to/dir` (explicit paths).
- **Unprotect**: `sudo bash safe-free/fs-protect/chattr-unprotect.sh --window-id <id>` (standard set) or `--window-id <id> /path/to/dir` (explicit paths). --window-id is REQUIRED (task 108: no unprotect without a window).
- **Verify**: `lsattr -d /path/to/dir`.

## Safety Rules
1. **Quarantine first**: unprotect ONLY immediately before a safe-free operation that needs the path writable, and re-protect immediately after. An unprotected spare list or ledger is a window, not a state.
2. **Scope**: only the standard set (live benches + spare list + ledger). Never apply +i to a whole root — freezing every dir under shared-target would break active builds.
3. **Ledger integration**: every +i/+a is recorded in `DELETE_LEDGER.jsonl` with action `CHATTR_PROTECT`; every -i/-a with action `CHATTR_UNPROTECT`. (The 106 executor logged these as `SNAPSHOT` — wrong data, corrected: a chattr event is not a snapshot.)

## Status on this VM (2026-11-20, task 086)
chattr is UNSUPPORTED on this VM's filesystem: `chattr +a` on a test file fails with "Operation not permitted". Both scripts fail loudly at the first chattr call here (exit 1, no success message, no ledger entry for a protection that did not happen). The protection is therefore NOT live on this box — the spare list and ledger are protected by the wrapper's gates and the ledger's hash chain, not by filesystem attributes. Task 112 verifies the live bench dirs and documents this.

**Asymmetry (proven at the 096–112 gate):** REMOVING flags succeeds where SETTING them fails — `chattr -i` and `chattr -a` return exit 0 on this filesystem (removing a flag that was never set is a no-op success), while `chattr +i` / `chattr +a` fail with "Operation not permitted". So the unprotect script "succeeds" here while the protect script fails. Ledger seq 32–35 (CHATTR_UNPROTECT, window `gate-test`) are the record of this: four no-op unprotects from the gate test, appended because the -i calls returned success. They stand (append-only) and are documented here — they do NOT mean the benches were ever +i.
