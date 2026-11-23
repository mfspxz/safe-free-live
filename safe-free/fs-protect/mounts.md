# Mount-level Protection

## Overview
For higher-security environments, live bench directories can be protected with read-only bind mounts during freeing windows: the kernel refuses writes to the mounted path, so no process — not even a stray recursive delete — can modify the bench while the mount is in place.

## Live Bench Protection (Bind Mounts)

### Mounting for Protection — TWO steps, not one
A single `mount --bind -o ro <dir> <dir>` does NOT make the mount read-only: the `ro` flag is ignored on the initial bind. The correct form is bind first, then remount read-only:
```bash
sudo mount --bind /home/hatch/workspace/organelle/factory/shared-target/fed-tools /home/hatch/workspace/organelle/factory/shared-target/fed-tools
sudo mount -o remount,ro,bind /home/hatch/workspace/organelle/factory/shared-target/fed-tools
```
Proven live at the 096–112 gate (2026-11-20): after the one-step form a write SUCCEEDED (not read-only); after the two-step form the same write failed with "Read-only file system".

### Unmounting for Maintenance
```bash
sudo umount /home/hatch/workspace/organelle/factory/shared-target/fed-tools
```
Plain `umount`, not lazy (`-l`): this is a deliberate maintenance step, and lazy unmount would leave the mount lingering until unused.

### Ledger Integration
Every mount/unmount action during a freeing window must be recorded in the ledger with the mount actions (NOT QUARANTINE/RESTORE — a mount is not a quarantine):
- **Mount**:
  `python3 safe-free/ledger/append_ledger.py <ledger> MOUNT_PROTECT <bench-dir> --reason "RO bind mount for protection" --window-id <id>`
- **Unmount**:
  `python3 safe-free/ledger/append_ledger.py <ledger> MOUNT_UNPROTECT <bench-dir> --reason "Unmounted RO bind mount" --window-id <id>`

## Comparison: chattr vs RO Mount
| Feature | chattr +i | RO Mount |
| :--- | :--- | :--- |
| Scope | Per file/dir | Per mount point |
| Root Bypass | Requires `chattr -i` | Requires `mount -o remount,rw,bind` |
| Performance | No overhead | No overhead |
| Granularity | High | Low |
| Works on this VM | NO (chattr unsupported, task 086) | YES (proven at the 096–112 gate) |

## Status on this VM
Bind mounts WORK here (proven live at the gate), unlike chattr. No bench dir is currently bind-mounted read-only — mounting is an operator action taken per freeing window, not a standing state. Mounts do not persist across exec sessions on this VM; each window mounts fresh.
