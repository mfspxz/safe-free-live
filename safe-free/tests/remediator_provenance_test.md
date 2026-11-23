# Test: Remediator Provenance Recording (Task 117)

## Result (orchestrator, 117 repair)
`safe-free/provenance/remediator.provenance.json` recorded with
REAL values, schema-valid, ledger seq 37 REBUILD:
- `source_commit`: `537ed21a12b65fa05eb5c508eab4725f5123bd31`
  (`git log -1` in the remediator dir, 2026-11-20 12:09:40Z).
  The factory repo tree is dirty (other lanes' scheduler
  files) but the remediator subdir itself is clean.
- `toolchain`: `rustc 1.99.0 (b940084d7 2026-09-28) / cargo
  1.99.0 (5f94df478 2026-08-27)` (live `rustc --version` /
  `cargo --version`).
- `inputs_hash`: `3973e477acf5eeb3e0b73bb5ff36305814ff5a0aefa81a846ac5469abfb8e85b`
  — tree hash of the 47 source files (remediator/ minus
  `target/`, `state/`, `*.log`), using the wrapper's
  `tree_hash` algorithm (sorted `sha256sum` output, hashed).
- `output_hash`: `326e60c3260b2fe5401f0d8776007768808189ce267cc4fdc5cb12e61154e786`
  — tree hash of remediator-build (2,150 files, 445M), same
  algorithm. The output EXISTS, so `LOST` would be wrong.
- `rebuild_cmd`: the 116 command (verbatim from the README).
- `rebuilt_at`: the recording time (tool behavior — it stamps
  `utcnow()`). The build itself completed ~13:13Z Nov 20 per
  the newest output mtime (`debug/factory-remediator.d`),
  which predates the deletion — the current tree's files
  carry their original build mtimes (consistent with a
  restore, not a recompile; the fix lane's record is
  main-ledger seq 16195).
- `builder`: `root` (the recorder; the actual rebuild was
  the fix lane, Nov 20).

The tool was run from `/tmp` to prove its absolute ledger
path works from any CWD. Chain verified OK after the append.

## What was wrong with the 117 executor's version
- The JSON said `output_hash: "LOST"` while the output exists
  (445M). The 117 CHECK forced this: it grepped for "LOST"
  unconditionally, though the task text is conditional ("if
  build output still exists, else LOST"). The check is fixed
  to require a real 64-hex hash.
- `timestamp: "2023-10-27T10:00:00Z"` — an invented date.
- `rebuild_cmd: UNKNOWN_NEEDS_USER` — the command was found
  at task 116 and not used.
- The executor rewrote `record_provenance.py`, dropping the
  115 `rebuilt_at`/`builder` fields and the absolute ledger
  path (back to the relative-path CWD trap), and added a
  `get_file_hash()` helper it never called. Tool restored
  byte-identical from the 115 version.

## Ledger note
Seq 36 (REBUILD, "echo build / test-output / test-inputs")
is the 114 driver test's dummy entry — a test fixture that
landed in the live ledger. It stands (append-only); the
113–130 gate notes it.
