#!/bin/bash
set -euo pipefail

# generate_sha.sh [file] — sha256sum <file> > <file>.sha256
# Default file: the live spare list at the shared-target root.
# The file argument is honoured (the run-test calls it with a temp file).
TARGET_ROOT="${SAFE_FREE_TARGET_ROOT:-/home/hatch/workspace/organelle/factory/shared-target}"
FILE="${1:-${TARGET_ROOT}/SPARE_LIST.json}"

if [[ ! -f "$FILE" ]]; then
    echo "Error: file not found: $FILE" >&2
    exit 1
fi

sha256sum "$FILE" > "${FILE}.sha256"
