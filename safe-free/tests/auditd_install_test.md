# Test: auditd Installation and Rule Deployment

## Objective
Verify that `install-auditd.sh` installs the audit daemon, deploys the `50-safe-free.rules` file, and activates the rules in the kernel.

## Prerequisites
- Dev machine / VM with sudo access.
- `safe-free/auditd/50-safe-free.rules` must exist.

## Execution Steps
1. Run the installer as root:
   `sudo bash safe-free/auditd/install-auditd.sh`
2. Verify package installation:
   `dpkg -l | grep auditd`
3. Verify rule file placement:
   `ls /etc/audit/rules.d/50-safe-free.rules`
4. Verify active kernel rules:
   `sudo auditctl -l`

## Test output (driver-appended)
