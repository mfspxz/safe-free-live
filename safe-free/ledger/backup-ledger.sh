#!/usr/bin/env bash
set -euo pipefail

# backup-ledger.sh: Backs up DELETE_LEDGER.jsonl to a separate volume
# and verifies the backup hash against the live hash.

# Paths
LEDGER_FILE="${LEDGER_FILE:-/home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl}"
BACKUP_DIR="/home/hatch/workspace/ledger-backup"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/DELETE_LEDGER_${TIMESTAMP}.jsonl"

# Ensure backup directory exists
mkdir -p "${BACKUP_DIR}"

if [[ ! -f "${LEDGER_FILE}" ]]; then
    echo "Error: Live ledger file not found at ${LEDGER_FILE}"
    exit 1
fi

# Compute live hash
LIVE_HASH=$(sha256sum "${LEDGER_FILE}" | awk '{print $1}')

# Perform atomic backup using temp file
TEMP_BACKUP="${BACKUP_FILE}.tmp"
cp -a "${LEDGER_FILE}" "${TEMP_BACKUP}"
mv "${TEMP_BACKUP}" "${BACKUP_FILE}"

# Compute backup hash
BACKUP_HASH=$(sha256sum "${BACKUP_FILE}" | awk '{print $1}')

# Verify
if [[ "${LIVE_HASH}" == "${BACKUP_HASH}" ]]; then
    echo "Backup successful: ${BACKUP_FILE}"
    echo "Hash verified: ${LIVE_HASH}"
    exit 0
else
    echo "Hash mismatch detected!"
    echo "Live:   ${LIVE_HASH}"
    echo "Backup: ${BACKUP_HASH}"
    # We do not delete the backup as it may be useful for forensics, 
    # but we exit with failure.
    exit 1
fi
