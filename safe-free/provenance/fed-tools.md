# Provenance: fed-tools (Task 129)

- **Path:** `~/workspace/organelle/factory/shared-target/fed-tools`
- **Kind:** live_bench (spare-list entry, NEVER_FREE)
- **Size:** 316M (verified on disk Nov 20)
- **Contents:** `CACHEDIR.TAG`, `debug/` (`fed-check` binary,
  `libfed_tools.rlib`, `deps/`, `build/`, `incremental/`,
  `examples/`)
- **What it is:** the fed-tools crate's per-job cargo target
  dir, created by the factory worker's per-job
  `CARGO_TARGET_DIR` convention. Shared setup documented in
  `live-bench.md`.
- **rebuild_cost_class:** NEVER
- **rebuild_cmd:** NEVER
- **Why NEVER:** no rebuild command is documented for this
  bench — a rebuild would mean re-running the owning job's
  cargo test from a clean target dir, and the exact
  job-to-dir mapping + test_cmd is not recorded.
- **TODO:** if the owning job's rebuild command is ever
  documented, record it here + update the spare-list entry
  via `update_spare_list.sh` (task 130's mechanism).
