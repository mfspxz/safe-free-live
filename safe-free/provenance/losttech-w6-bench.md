# Provenance: losttech-w6-bench (Task 129)

- **Path:** `~/workspace/organelle/factory/shared-target/losttech-w6-bench`
- **Kind:** live_bench (spare-list entry, NEVER_FREE)
- **Size:** 693M (verified on disk Nov 20)
- **Contents:** `CACHEDIR.TAG`, `debug/`
- **What it is:** the lost-tech programme wave 6 benchmark's
  per-job cargo target dir, created by the factory worker's
  per-job `CARGO_TARGET_DIR` convention. Shared setup
  documented in `live-bench.md`.
- **rebuild_cost_class:** NEVER
- **rebuild_cmd:** NEVER
- **Why NEVER:** no rebuild command is documented for this
  bench — a rebuild would mean re-running the owning
  lost-tech job's cargo test from a clean target dir, and
  the exact job-to-dir mapping + test_cmd is not recorded.
- **TODO:** if the owning job's rebuild command is ever
  documented, record it here + update the spare-list entry
  via `update_spare_list.sh` (task 130's mechanism).
