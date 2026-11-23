#!/bin/bash
set -euo pipefail

# verify_sha.sh <file> [sha256-file] — sha256sum -c. Exit non-zero on mismatch.
# One arg: checks <file>.sha256. Two args: checks the given sha file.
# generate_sha.sh writes absolute paths into the .sha256 file, so
# sha256sum -c works from any directory — no temp-dir dance needed.
if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    echo "Usage: $0 <file> [sha256-file]" >&2
    exit 1
fi

FILE="${1:?file required}"
SHA_FILE="${2:-${FILE}.sha256}"

if [[ ! -f "$SHA_FILE" ]]; then
    echo "Error: sha256 file not found: $SHA_FILE" >&2
    exit 1
fi

sha256sum -c "$SHA_FILE"
