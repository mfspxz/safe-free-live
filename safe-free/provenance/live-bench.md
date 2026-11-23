# Live Bench Provenance Documentation (Task 123)

## What the live benches are
Four per-job cargo target dirs under
`~/workspace/organelle/factory/shared-target/`, created by
the factory worker's per-job `CARGO_TARGET_DIR` convention
(`workers/worker.py` lines 298–303 — the same mechanism as
the OQ-1 target dir, task 122). They are BUILD CACHES for
benchmark jobs, not hardware. Verified on disk Nov 20:

| dir | size | contents |
| --- | --- | --- |
| fed-tools | 316M | `CACHEDIR.TAG`, `debug/` (`fed-check` binary, `libfed_tools.rlib`, `deps/`, `build/`, `incremental/`) |
| losttech-w2-j1-bench | 44M | `CACHEDIR.TAG`, `debug/` (deps, build, incremental) |
| losttech-w4-j2 | 366M | `CACHEDIR.TAG`, `debug/` |
| losttech-w6-bench | 693M | `CACHEDIR.TAG`, `debug/` |

Total ~1.4 GB. The names are lost-tech programme job tags
(wave 2 job 1, wave 4 job 2, wave 6); fed-tools is the
fed-tools crate's target dir.

## Bench setup — how a bench is built
1. A factory job runs unit work through `workers/worker.py`,
   which sets `CARGO_TARGET_DIR` to
   `shared-target/<job>` and runs the assignment's
   `test_cmd` (usually `cargo test`) in the unit worktree.
2. Cargo compiles the job's dependency tree once into that
   dir and reuses it for every unit in the job (the
   per-job rule exists because cargo fingerprints by
   name — a shared dir across jobs ran stale binaries).
3. The bench dir accumulates compiled artifacts: the job's
   binaries, rlibs, dependency builds, fingerprints, and
   incremental state.

## Inputs / outputs
- **Inputs:** the owning job's source tree + its
  `Cargo.toml`/`Cargo.lock` dependency set + the toolchain
  (rustc/cargo). The job's assignment (test_cmd, provider)
  is the build spec.
- **Outputs:** compiled test binaries + rlibs + the
  benchmark results the owning job's tests produce. The
  bench dir itself is a CACHE, not a deliverable — the
  deliverables are the job's receipts + test results.

## Rebuildability
- **rebuild_cost_class: NEVER**
- **rebuild_cmd: NEVER**

No per-bench rebuild command is documented anywhere
searched: no assignment file names these four dirs' rebuild
(a rebuild would mean re-running the owning lost-tech job's
full cargo test from a clean target dir, and the exact
job-to-dir mapping + test_cmd per bench is not recorded).
The class means "do not free, do not attempt a rebuild"
— the cost is the absence of a recorded rebuild path, not
a measured duration. Spare list: all four are NEVER_FREE.

## Executor note
The 123 executor's version described the benches as
"physical/virtual hardware... Hardware-in-the-loop (HIL)
test results... Physical connectivity to target devices"
— invented. They are cargo target dirs (verified above).
It also rewrote REBUILD_COSTS.md from scratch with an
invented CLASS_0..3 scheme and invented costs (remediator
15 min, OQ-1 60 min, wrong paths, wrong provenance
filenames) — restored from the 122 version; the 124/125
commits were made on top of the gutted file and are
repaired in the same commit as this document.
