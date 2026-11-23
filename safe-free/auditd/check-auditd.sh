#!/usr/bin/env bash
set -euo pipefail

# check-auditd.sh: Verifies that auditd is active and the safe-free rules are loaded.
# This is a prerequisite for any quarantine or hard-delete operation.

# Check if auditd service is running
if ! systemctl is-active --quiet auditd; then
    echo "FAIL: auditd service is not running"
    exit 1
fi

# Check if the specific safe-free rules are loaded into the kernel
# We look for the rule file name or a unique identifier in auditctl -l
# Since rules are typically loaded from /etc/audit/rules.d/50-safe-free.rules,
# we check the active rule list for a signature string.
# We assume the rules contain a comment or a specific watch on the quarantine/shared-target.
if ! auditctl -l | grep -q "safe-free"; then
    echo "FAIL: safe-free audit rules are not loaded in the kernel"
    exit 1
fi

echo "PASS: auditd is active and safe-free rules are loaded"
exit 0
