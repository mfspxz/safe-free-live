# Test: auditd status check

## Objective
Verify that `safe-free/auditd/check-auditd.sh` correctly detects the state of the audit daemon and the presence of the safe-free rules.

## Test Cases
1. **Auditd Down**: Stop `auditd` service $\rightarrow$ script must exit 1.
2. **Rules Missing**: Start `auditd` but clear rules $\rightarrow$ script must exit 1.
3. **Healthy State**: Start `auditd` and load `50-safe-free.rules` $\rightarrow$ script must exit 0.

## Test output (driver-appended)
