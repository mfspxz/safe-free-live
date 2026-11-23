# Auditd Deletion Test: Traceability Verification

## Objective
Verify that when a file is moved to quarantine by the `safe-free` wrapper, `auditd` captures the event with sufficient metadata (UID, PID, PPID, and the command executed) to ensure a forensic trail.

## Setup
1. Ensure `auditd` is running and rules in `safe-free/auditd/50-safe-free.rules` are loaded.
2. Create a dummy file in a directory monitored by the audit rules.
3. Execute the `safe-free --quarantine` command on that file.

## Test Steps
1. **Create Target**:
   `touch /home/hatch/workspace/organelle/factory/shared-target/audit_test_file.tmp`
2. **Execute Deletion**:
   `safe-free --quarantine /home/hatch/workspace/organelle/factory/shared-target/audit_test_file.tmp`
3. **Query Audit Log**:
   `sudo ausearch -f /home/hatch/workspace/organelle/factory/shared-target/audit_test_file.tmp`

## Expected Result
The `ausearch` output must contain:
- `uid=`: The user ID of the actor.
- `pid=`: The process ID of the `safe-free` wrapper.
- `ppid=`: The parent process ID (e.g., the shell).
- `exe=`: The path to the executable (bash or python).
- `cmd=`: The exact command line used to trigger the move.

## Test output (driver-appended)
