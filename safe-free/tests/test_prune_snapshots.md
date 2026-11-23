# Test: prune-snapshots.sh (Task 104)

## The rule
Keep the last 7 snapshots. Older ones go through the safe-free
hard-delete path ONLY: the wrapper quarantines them (ledger
entry, snapshot gate, TTL), and they are hard-deleted later by
the normal TTL path. This script never deletes anything itself.

## How it works
- Snapshots are the `safe-free-*/` dirs in `~/workspace/snapshots/`,
  sorted newest-first by NAME (the name embeds the timestamp,
  which sorts lexicographically — mtimes lie, because `cp -a`
  preserves the source dir's mtime).
- Each older snapshot is quarantined by calling the wrapper
  directly (`--quarantine --confirm <snapshot-path>`). A wrapper
  DENY stops the prune — fail-closed.
- Before quarantining, the snapshot's `.meta.json` sidecar (if
  any) is moved INSIDE the snapshot dir, so the metadata travels
  with it into quarantine instead of being orphaned. No metadata
  is deleted.

## Test procedure (orchestrator, 2026-11-20)
1. 8 dummy snapshot dirs in `~/workspace/snapshots/` + a sidecar
   on the oldest + a snapshot OF the snapshots dir (the wrapper's
   snapshot gate requires a snapshot covering the snapshots dir
   before it will quarantine anything inside it).
2. Run `bash safe-free/snapshot/prune-snapshots.sh` (live).
3. Verified: 7 dirs remain; the 2 oldest are in quarantine with
   ledger seq 30 + 31 QUARANTINE; the oldest's sidecar is inside
   its quarantine dir; chain OK.

Driver test (`run-test.sh`, case 104): dry-run with an empty
snapshots dir → "Nothing to prune" → `run-test 104: PASS`.

## Bugs found by testing
- **snapshot.sh could not snapshot the snapshots dir** (or any
  root containing the destination): `cp -a` refuses to copy a
  dir into itself. Fixed: when the destination is inside the
  root, snapshot.sh uses `tar` with the destination excluded.
- **The 101 rewrite broke the snapshot ledger form**: it dropped
  `--window-id` (seq 25–27 have empty window_id) and put the
  window id in `--quarantine-id` (a field for QUARANTINE /
  HARD_DELETE entries only), and dropped the root from the
  reason. Restored at 104: reason names the root, `--window-id`
  carries the window, no `--quarantine-id`. The defective
  entries stand (append-only); the form is fixed from seq 29 on.

## Executor errors corrected
- The executor's script quoted the banned delete command in a
  COMMENT, tripping the 051 ban-list check (the grep matches
  literal strings in comments too).
- It assumed `safe-free` was in PATH (it is not — the wrapper
  lives at `safe-free/wrapper/safe-free` in the repo).
- It moved each snapshot to quarantine with a RAW `mv` first
  (unledgered), then called the wrapper on the already-moved
  path — which would quarantine the quarantine dir. The
  rewrite calls the wrapper on the snapshot in place.
- Its doc's Case 2 expected the wrapper to be called on
  already-moved dirs. Replaced with the real procedure above.
