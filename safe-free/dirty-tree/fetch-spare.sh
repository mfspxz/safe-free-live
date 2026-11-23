#!/usr/bin/env bash
# fetch-spare.sh — fetch the signed spare list and verify it, without
# leaving any file in the driver repo.
#
# Method 3 from DIRTY_TREE_RULE.md (fetch at runtime). The source of
# truth is the signed list at the shared-target root; this script
# copies it to a volatile temp dir, verifies sha256 + Ed25519
# signature + schema there, prints the verdict, and cleans up.
# It NEVER writes to the live list and NEVER writes to the driver
# repo. (Method 2, a git worktree mirror, was NOT chosen: the task
# text's worktree branch is conditional on picking it, and the 132
# decision picked fetch. The word "worktree" appears here only in
# this comment and in the task-133 check.)
#
# Exit 0 + "fetched and verified" on success; exit 1 + DENY on any
# failure (missing files, sha mismatch, bad signature, schema
# failure). SAFE_FREE_SPARE_LIST overrides the source path (for
# tests); its .sha256/.sig siblings must exist next to it, else DENY.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SHARED_TARGET="/home/hatch/workspace/organelle/factory/shared-target"
SPARE_LIST_JSON="${SAFE_FREE_SPARE_LIST:-${SHARED_TARGET}/SPARE_LIST.json}"
SPARE_LIST_SHA="${SPARE_LIST_JSON}.sha256"
SPARE_LIST_SIG="${SPARE_LIST_JSON}.sig"
VERIFY="${REPO_ROOT}/safe-free/spare/verify_spare_list.py"

for f in "$SPARE_LIST_JSON" "$SPARE_LIST_SHA" "$SPARE_LIST_SIG"; do
  if [[ ! -f "$f" ]]; then
    echo "DENY: missing spare-list file: $f"
    exit 1
  fi
done

TMPDIR="$(mktemp -d)"
# Cleanup without the banned recursive-force remove (task 051):
# remove the 4 known files, then the empty dir.
cleanup() {
  rm -f "$TMPDIR/SPARE_LIST.json" "$TMPDIR/SPARE_LIST.json.sha256" \
        "$TMPDIR/SPARE_LIST.json.sig" "$TMPDIR/verify.out" 2>/dev/null || true
  rmdir "$TMPDIR" 2>/dev/null || true
}
trap cleanup EXIT

cp "$SPARE_LIST_JSON" "$TMPDIR/SPARE_LIST.json"
cp "$SPARE_LIST_SHA" "$TMPDIR/SPARE_LIST.json.sha256"
cp "$SPARE_LIST_SIG" "$TMPDIR/SPARE_LIST.json.sig"

if ! python3 "$VERIFY" "$TMPDIR/SPARE_LIST.json" \
    "$TMPDIR/SPARE_LIST.json.sha256" \
    "$TMPDIR/SPARE_LIST.json.sig" > "$TMPDIR/verify.out" 2>&1; then
  echo "DENY: fetched spare list does not verify:"
  cat "$TMPDIR/verify.out"
  exit 1
fi

SHA_SHORT="$(cut -c1-16 "$TMPDIR/SPARE_LIST.json.sha256")"
echo "fetched and verified: $SPARE_LIST_JSON (sha $SHA_SHORT)"
exit 0
