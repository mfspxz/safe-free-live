# Safe-Free Framework

This directory implements the safe-free protocol to protect build directories and critical assets from accidental deletion.

## Structure

- `wrapper/`: Main execution entry points and quarantine management.
- `auditd/`: Audit rules and verification scripts for filesystem monitoring.
- `spare/`: Management and verification of the signed spare list.
- `ledger/`: Hash-chained ledger for recording all quarantine and delete actions.
- `snapshot/`: Btrfs/ZFS snapshotting and restoration logic.
- `tests/`: Test fixtures and validation documentation.

## Core Principles

1. **Quarantine-First**: No path is ever hard-deleted directly. Everything moves to `~/workspace/quarantine/` first.
2. **Spare List Truth**: The signed `SPARE-LIST.json` is the absolute source of truth for protected paths.
3. **Ledger Integrity**: Every action is recorded in a hash-chained ledger to prevent silent deletions.
4. **Snapshot Requirement**: A valid snapshot must exist within the last 24 hours before any destructive operation.
