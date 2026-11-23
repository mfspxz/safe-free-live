# Snapshot Management

This directory contains tools for creating and restoring snapshots of the `shared-target` root to ensure data recoverability before any quarantine or hard-delete operations.

## Overview

Snapshots are required by the `safe-free` wrapper. A snapshot of the target root must have been taken within the last 24 hours before `--quarantine` or `--hard-delete` actions are permitted — and the snapshot must COVER the path (its recorded root, from the `.meta.json` sidecar `snapshot.sh` writes, must be the path itself or an ancestor of it). A snapshot of another root does not count.

## Commands

### 1. Create a Snapshot
Creates a point-in-time copy of the target root.
```bash
bash safe-free/snapshot/snapshot.sh --window-id <id> [--root <path>]
```
- `--window-id`: A unique identifier for the snapshot window.
- `--root`: Optional. Defaults to `~/workspace/organelle/factory/shared-target`.
- **Behavior**: Detects the filesystem (ZFS, Btrfs, or generic) and uses the most efficient method (`zfs snapshot`, `btrfs subvolume snapshot`, or `cp -a`). Writes a `.meta.json` sidecar recording the root, and appends a `SNAPSHOT` entry to the ledger.
- **Self-containment**: when the destination lives inside the root being snapshotted (e.g. snapshotting `~/workspace/snapshots/` itself, which the prune path needs), `cp -a` cannot copy a dir into itself — the script uses `tar` with the destination excluded instead.

### 2. List Snapshots
Lists all existing snapshots and their timestamps.
```bash
bash safe-free/snapshot/list-snapshots.sh
```

### 3. Restore from Snapshot
Restores the target root to the state of a specific snapshot.
```bash
bash safe-free/snapshot/restore-from-snapshot.sh <snapshot-path> <target-root>
```
- `<snapshot-path>`: The path to the snapshot to restore from.
- `<target-root>`: The destination path to be restored.
- **Behavior**: Copy-over restore — every file in the snapshot is copied back (`cp -a`) and sha256-verified against the snapshot, then a `RESTORE` entry is appended to the ledger. Restore never deletes: files in the target that are not in the snapshot are left alone.
- **Not a rollback**: this tool does NOT do a `zfs rollback` (or a btrfs subvolume restore). A zfs snapshot is a dataset name, not a directory, so this script refuses it; rolling a zfs dataset back is a destructive manual operation outside safe-free.

### 4. Prune Snapshots
Keeps the last 7 snapshots; older ones are quarantined via the safe-free wrapper.
```bash
bash safe-free/snapshot/prune-snapshots.sh [--dry-run]
```

## Storage Location
Snapshots are stored in `~/workspace/snapshots/` as `safe-free-<timestamp>-<window-id>/` (a directory for cp-a and btrfs snapshots; a dataset name for zfs), with a metadata sidecar `safe-free-<timestamp>-<window-id>.meta.json` next to it recording the root it covers.

## Retention (Task 105)
1. **Minimum count**: keep at least 7 snapshots at all times. Enforced by `prune-snapshots.sh`, which keeps the 7 newest by name.
2. **HIGH-cost paths**: snapshots covering HIGH-cost paths (see `safe-free/provenance/REBUILD_COSTS.md`, tasks 113–130 — not yet written) must be retained for at least 30 days.
3. **Enforcement gap (honest)**: `prune-snapshots.sh` knows nothing about cost — it keeps the 7 newest regardless. The 30-day HIGH-cost rule is POLICY, enforced by the operator: before pruning, check the rebuild costs and do not let a HIGH-cost snapshot younger than 30 days be pruned. Cost-aware pruning is future work, not a present feature.
4. **Pre-operation requirement**: a snapshot of the target root must be taken within the last 24 hours before any `--quarantine` or `--hard-delete` operation is permitted by the `safe-free` wrapper.
