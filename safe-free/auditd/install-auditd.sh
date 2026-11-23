#!/usr/bin/env bash
set -euo pipefail

# install-auditd.sh: Deploys safe-free audit rules to the system.
# This script must be run as root.

RULES_FILE="50-safe-free.rules"
TARGET_DIR="/etc/audit/rules.d"

if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root" 
   exit 1
fi

# 1. Install auditd package
echo "Installing auditd..."
apt-get update -qq
apt-get install -y -qq auditd

# 2. Ensure rules directory exists
mkdir -p "${TARGET_DIR}"

# 3. Copy the rules file from the repo to the system config
# We assume the script is run from the safe-free/auditd/ directory or 
# the repo root. We look for the rules file relative to the script location.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RULES_PATH="${SCRIPT_DIR}/${RULES_FILE}"

if [[ ! -f "${RULES_PATH}" ]]; then
    echo "Error: Rules file ${RULES_PATH} not found."
    exit 1
fi

echo "Deploying rules from ${RULES_PATH} to ${TARGET_DIR}..."
cp "${RULES_PATH}" "${TARGET_DIR}/"

# 4. Restart auditd to apply rules
# auditd usually requires 'service auditd restart' or 'augenrules --load'
echo "Loading rules..."
if command -v augenrules >/dev/null 2>&1; then
    augenrules --load
else
    service auditd restart
fi

# 5. Verification
echo "Verifying active rules..."
if auditctl -l | grep -q "safe-free"; then
    echo "SUCCESS: safe-free audit rules are active."
else
    echo "FAILURE: safe-free rules not found in auditctl -l output."
    exit 1
fi
