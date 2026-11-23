# Mongo-Atlas Rebuild (Task 118)

## rebuild_cmd
`rebuild_cmd: UNKNOWN_NEEDS_USER`

No exact rebuild command exists in any build script, Makefile,
or README for the Atlas ping binary. This is the searched
verdict, not a default — see the search evidence below.

## The source (verified present)
`~/workspace/mongo-atlas/` — Rust crate, package `mongo-atlas`
v0.1.0, edition 2021, deps `mongodb = "3"` + `tokio full`,
single `src/main.rs`: the Atlas connectivity probe (reads
`MONGODB_URI`, pings the admin database, reports the client IP
Atlas sees). Binary name `mongo-atlas` (package name + the
usage line in main.rs: `./mongo-atlas`). NOT a git repo.
Task 119 verifies the source intact in full.

## Search evidence (what was checked, what it showed)
- **Source dir root:** `Cargo.toml`, `Cargo.lock`,
  `FREE-TIER-LIMITS.md`, `job2/`, `sections/`, `src/`. NO
  README, NO Makefile, NO build script (`.sh`), NO build log.
- **`job2/BUILD-REPORT.md`:** about `job2/receipts-mirror`
  (a DIFFERENT crate — the receipts-index mirror), NOT the
  ping binary. It states explicitly: "`cargo` was never run
  in `~/workspace/mongo-atlas/` itself." Its commands
  (`cargo check --offline -j1`, `cargo test --offline -j1`)
  are receipts-mirror's, not the ping binary's.
- **`job2/TOOLING-NOTES.md`:** its cargo commands are the
  bson driver probe (`cargo check --offline -j1 -p bson`)
  and receipts-mirror. It notes a full `cargo build` was
  "NOT yet measured" in that context.
- **`sections/`:** capacity/restriction/auth docs (01-02,
  03-05, 06-practical) — no build commands.
- **Main ledger grep:** no ping-binary build record found.
  The one "31 min" hit is a DUCKDB build (85 crates in
  31 min) — unrelated.
- **The spare list itself** already flags this: "FLAG: exact
  rebuild command unknown - needs the build script or Zack."

## What is unknown (so it can be resolved, not guessed)
- Release (`--release`) or debug build? The deleted output
  dir gives no answer.
- Flags: `--offline`? `-j1`? (The job2 lane used `--offline
  -j1` for OOM safety — a precedent, not the ping command.)
- Target mechanism: was `shared-target/mongo-atlas` a
  `CARGO_TARGET_DIR`, or a copy of an in-place build? The
  output dir's absence leaves no trace.
- A generic `cargo build --release` is the OBVIOUS default
  but it is NOT the exact command — stating it as the
  rebuild_cmd would be inventing, which task 118 forbids.

## The 31-minute figure: asserted, not measured
The work order (task 120) and the spare list both say the
rebuild takes 31 minutes, but no measurement record was
found anywhere searched. Treat 31 min as UNPROVEN until
task 120 runs the rebuild with a real timer (start timer,
end timer, record actual minutes).

## Executor note
The 118 executor reached the same UNKNOWN verdict but its
doc was two lines with no literal `rebuild_cmd` key (the
check failed) and no search evidence. This document is the
orchestrator's searched version.

## Source verification (task 119) — source intact
Verified Nov 20 by the orchestrator. Full detail in
`safe-free/tests/mongo-atlas-source-verify.md`.

- `git status` in `~/workspace/mongo-atlas/`: `fatal: not a
  git repository (or any parent up to mount point /home)`.
- `git log -1`: the same fatal. The source is NOT in git,
  so the task's git steps cannot produce a commit hash —
  there is no commit to record. (The 119 executor's draft
  assumed a clean git tree; wrong.)
- File list: 81 source files (excluding `target*/` build
  artifacts), all present: `Cargo.toml`, `Cargo.lock`,
  `src/main.rs`, `FREE-TIER-LIMITS.md`, the full `job2/`
  set (spec, pick, build report, tooling notes, driver
  probe, toolchain probe, receipts-mirror crate + tests),
  `sections/` (01-02, 03-05, 06-practical, SOURCES).
- `src/main.rs`: 47 lines, complete (ends `Ok(())`), sha256
  `fc61951e59856989a45c45597c923f1e6c0193e0621c0750611777d7699dbd5b`.
- `Cargo.toml` sha256 `f03d511fc21c025e40ca0ec028a5a25f1339142420eeee55f1a077be03fd92de`;
  `Cargo.lock` sha256 `f345525a9e6a4656d6d038980b30299cba4cf302dff9e0cb4cc4796db8b87414`.
- Signature spot-checks: `pl wsign verify` OK on
  `FREE-TIER-LIMITS.md`, `job2/BUILD-REPORT.md`,
  `sections/SOURCES.md`.

Verdict: source intact by file evidence. No source_commit
is recordable (no git repo) — the mongo-atlas provenance
record must carry `source_commit: NO_GIT_REPO`, not an
invented hash.

## Rebuild prep (task 120) — PREP ONLY, do not rebuild yet
The rebuild runs ONLY when the write window opens (the
131–144 WRITE_WINDOW_CHECKLIST includes "rebuild
mongo-atlas"). This section is the prep. No rebuild has run.

### Timer protocol
1. **Start timer**: `START=$(date +%s)` + record the UTC
   ISO start timestamp.
2. **Execute the rebuild** (command TBD — see below).
3. **End timer**: `END=$(date +%s)`; elapsed minutes =
   `((END - START) / 60)`. Record the actual minutes —
   do NOT copy 31.
4. **Capture hashes**: inputs_hash (source tree hash, the
   117 method) + output_hash (tree hash of the rebuilt
   output). `source_commit` is `NO_GIT_REPO` (task 119);
   `toolchain` is the live `rustc`/`cargo --version`.
5. **Record provenance** via `record_provenance.py` (the
   114 interface), which appends the REBUILD ledger entry.

### The command problem (unresolved)
The rebuild command is still `UNKNOWN_NEEDS_USER` (task
118). The rebuild CANNOT run until the command is resolved
— by Zack, or by finding the build script. The obvious
default (`cargo build --release` in `~/workspace/mongo-atlas/`)
is NOT the exact command and must not be run as if it were:
release-vs-debug, flags, and the target-dir mechanism are
all unknown. The binary produced is named `mongo-atlas`
(package name), not `ping` — "ping" is what it does.

### The 31-minute figure
Task 125 states mongo-atlas 31 = MEASURED (from user).
No independent timer proof was found in the ledger or
workspace (task 118), so the 31 stands as user-asserted
until this rebuild produces the timer proof. The rebuild's
measured minutes REPLACE the assertion if they differ.

### Executor note
The 120 executor rewrote this whole document (93 lines →
23) with a prep stub that called the binary `ping`, listed
"Source commit hash" as a step (there is no git repo), and
stated "Expected: ~31 min" as if measured. Restored from
HEAD; the prep is an APPENDED section with the corrections.

## Rebuild verification (task 121) — PENDING
Status: **PENDING**. The rebuild has not run (task 120 is
PREP ONLY; the write window has not opened), so there is
no output to verify and no baseline to match against.

- **No expected baseline exists.** The pre-deletion output
  hash was never recorded anywhere — the deletion predates
  the DELETE_LEDGER and safe-free. There is nothing to
  compare a rebuilt hash TO. The task's first branch
  ("verify output_hash matches expected if known") does
  not apply.
- **After the rebuild**, the task's second branch applies:
  the new output_hash is recorded as the NEW baseline via
  `record_provenance.py` (which appends the REBUILD ledger
  entry). `verify_rebuild.py` (task 126) then verifies
  inputs_hash still matches + output_hash if present.
- **Do NOT claim identical** if a future hash differs from
  the baseline — a difference is a difference; record it
  and investigate, never wave it through.

### Executor note
The 121 executor never touched this document (the check
failed twice), gutted `record_provenance.py` again
(restored byte-identical from HEAD), and left a FAKE
`verify_rebuild.py` that printed ALLOW for any JSON with
an output_hash without hashing anything on disk. Deleted —
task 126 builds the real verifier.
