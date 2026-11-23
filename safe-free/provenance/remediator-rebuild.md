# Remediator Rebuild (Task 116)

## rebuild_cmd (verbatim from the source README)
Source: `~/workspace/organelle/factory/remediator/README.md`,
"Building / testing" section, lines 117–122. Quoted verbatim:

```bash
export PATH="$HOME/.cargo/bin:$PATH"
CARGO_BUILD_JOBS=2 CARGO_TARGET_DIR=~/workspace/organelle/factory/shared-target/remediator-build cargo test
```

`rebuild_cmd`:
`CARGO_BUILD_JOBS=2 CARGO_TARGET_DIR=~/workspace/organelle/factory/shared-target/remediator-build cargo test`
(run from `~/workspace/organelle/factory/remediator/`, with
`$HOME/.cargo/bin` on PATH. The README adds: "Check `free`
first; never OOM the box. Expected: all green.")

## Why this is the right command (evidence, not assertion)
- The `CARGO_TARGET_DIR` in the command IS the spare-listed
  path: `~/workspace/organelle/factory/shared-target/remediator-build`.
  Running it rebuilds exactly the directory that was lost.
- The build output is present on disk: 445M, verified Nov 20.
- The fix lane rebuilt it with this command on Nov 20 after
  the deletion (parent-verified, main-ledger seq 16195).
- The crate is `factory-remediator` (Cargo.toml, edition
  2021), 8/8 factory-built units (u1–u8), `cargo test` is
  both the build and the verification gate (148/148 tests
  at the fix-lane verification).

## Rebuild cost: NOT measured
The fix lane's rebuild duration is not recoverable:
`cargo-test-fixlane.log` is 0 bytes, and `build.log`
(713 bytes, Nov 20 05:35) predates the deletion. No number
is stated here — task 120's pattern (start timer, end
timer, record actual minutes) is the way to measure it.
Do NOT copy a cost from another build.

## Follow-up: the spare list entry is stale
The live SPARE_LIST.json still says `rebuild_cmd: "NEVER"`,
`rebuild_cost_min: 9999`, class `NEVER` for remediator-build.
That was written before the command was found. It needs
updating via `safe-free/spare/update_spare_list.sh` (which
re-signs + ledger-logs the change) — flagged for the
113–130 gate, out of task 116's scope (116's deliverable
is this document).

## Executor note
The 116 executor rewrote PROVENANCE.md (gutted the 113
field list + trust model) and record_provenance.py (dropped
the 115 `rebuilt_at`/`builder` fields) before its apply
failed and produced no deliverable. Both restored
byte-identical from HEAD. This document was written by the
orchestrator from the README, not generated.
