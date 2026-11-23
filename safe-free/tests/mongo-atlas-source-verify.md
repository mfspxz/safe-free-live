# Mongo-Atlas Source Integrity Verification (Task 119)

## Verdict: source intact (by file evidence, not git)
Verified Nov 20 by the orchestrator. The source tree at
`~/workspace/mongo-atlas/` is complete and intact. It is NOT
a git repo, so the task's `git status` / `git log -1` steps
produce no commit hash — that is a fact about the source,
not a failure of the verification.

## 1. git status
```text
$ git status
fatal: not a git repository (or any parent up to mount point /home)
Stopping at filesystem boundary (GIT_DISCOVERY_ACROSS_FILESYSTEM not set).
```

## 2. git log -1
```text
$ git log -1
fatal: not a git repository (or any parent up to mount point /home)
Stopping at filesystem boundary (GIT_DISCOVERY_ACROSS_FILESYSTEM not set).
```
No commit hash exists to record. The mongo-atlas provenance
record must carry `source_commit: NO_GIT_REPO`, never an
invented hash.

## 3. File list (81 source files, target dirs excluded)
`Cargo.toml`, `Cargo.lock`, `FREE-TIER-LIMITS.md` (+ .sig),
`src/main.rs`, `job2/` (BUILD-REPORT, CANDIDATE-ANALYSIS,
JOB2-PICK, JOB2-SPEC, TARGETS-STATE, TOOLING-NOTES — all +
.sig; driver-probe + toolchain-probe crates; receipts-mirror
crate: README, RUNBOOK, 11 src modules, 5 tests, 2 fixtures
— all + .sig; scratch + staging files), `sections/`
(01-02-capacity, 03-05-restrictions-auth-monitoring,
06-practical, SOURCES — all + .sig). Full listing was run
with `find . -type f -not -path '*/target*/*'`; count 81.

## 4. Content proof (hashes)
- `src/main.rs`: 47 lines, complete (ends `Ok(())`),
  sha256 `fc61951e59856989a45c45597c923f1e6c0193e0621c0750611777d7699dbd5b`.
- `Cargo.toml`: sha256 `f03d511fc21c025e40ca0ec028a5a25f1339142420eeee55f1a077be03fd92de`.
- `Cargo.lock`: sha256 `f345525a9e6a4656d6d038980b30299cba4cf302dff9e0cb4cc4796db8b87414`.
- `pl wsign verify`: OK on `FREE-TIER-LIMITS.md`,
  `job2/BUILD-REPORT.md`, `sections/SOURCES.md`.

## Executor errors corrected
- The 119 executor rewrote `mongo-atlas-rebuild.md` from
  scratch, dropping the entire 118 searched verdict (the
  guard caught it via the 118 check). Restored
  byte-identical from HEAD; the verification is an APPENDED
  section, not a rewrite.
- Its draft assumed a clean git tree ("Expected: nothing to
  commit, working tree clean") — the source is not a git
  repo at all. Corrected above with the real outputs.
