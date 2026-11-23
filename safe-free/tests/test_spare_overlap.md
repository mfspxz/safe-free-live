# Test: Spare List Overlap Protection

## Objective
Verify that `safe-free --quarantine` denies when a NEVER_FREE entry
overlaps the target:
1. Target path is exactly a spare entry.
2. Target path is inside a spare entry.
3. A spare entry is inside the target path.

QUARANTINE_ONLY overlaps do NOT deny here — they fall through to the
rebuild-cost gate (task 042). All 7 current entries are NEVER_FREE.

The spare list is the v2 object format (`{schema_version: 2, entries:
[{path, kind, protection, ...}]}`) — NOT a bare array of strings.
Tests below use the REAL signed list at the shared-target root, so
spare verification passes. A fixture list must be genuinely signed
(`pl wsign`) to pass verification; mock .sha256/.sig files DENY.

## Test Cases (real list)

### Case 1: Exact Match
- **Command**: `safe-free --quarantine /home/hatch/workspace/organelle/factory/shared-target/remediator-build`
- **Expected**: DENY + `SPARE_DENY` ledger entry (once append_ledger.py exists, tasks 071+).

### Case 2: Target Inside Spare
- **Command**: `safe-free --quarantine /home/hatch/workspace/organelle/factory/shared-target/remediator-build/subdir`
- **Expected**: DENY + `SPARE_DENY` ledger entry.

### Case 3: Spare Inside Target
- **Command**: `safe-free --quarantine /home/hatch/workspace/organelle/factory`
- **Expected**: DENY + `SPARE_DENY` ledger entry (remediator-build and the benches sit under it).

### Case 4: No Overlap
- **Command**: `safe-free --quarantine /tmp`
- **Expected**: spare check passes (reaches the quarantine placeholder, which reports not-implemented).

## Test output (driver-appended)
