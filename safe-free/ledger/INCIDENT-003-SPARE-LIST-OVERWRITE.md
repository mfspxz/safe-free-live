# SF-INC-003: Task-130 Executor Overwrote the Live Spare List

## What happened
2026-11-20 ~19:46 CST (01:46Z Nov 21), during task 130
(spare-list vs REBUILD_COSTS reconciliation), the NIM
executor overwrote the LIVE
`shared-target/SPARE_LIST.json` with a bare JSON list of 7
entries carrying only 4 fields each (path, rebuild_cost_min,
rebuild_class, rebuild_cmd), relative paths
("remediator-build"), no schema_version, no updated_at, no
protection/kind/hashes/owner/notes. 1099 bytes, mode 600.

The intent was the 130 reconciliation itself (its doc says
so): it applied the 116 remediator command and the 122 OQ-1
command. The execution destroyed the v2 format. It never
re-signed (its doc assumed "Driver will re-sign first" —
but the checks FAILED on the broken format, so the driver's
re-sign step never ran).

## Detection
The run-test 130 crashed: `AttributeError: 'list' object
has no attribute 'get'` — the test expected a dict with
"entries". The orchestrator's diagnosis found the live list
was a list, the verifier DENY'd (sha mismatch vs the 17:49
.sha256), and the wrapper was fail-closed (DENY ALL) until
the recovery landed. Ledger seqs 38–39 are SPARE_VERIFY_FAIL
entries from the incident window — the fail-closed machinery
logging the breakage, working as designed.

## Recovery (proven, not asserted)
Byte-exact recovery was IMPOSSIBLE: `update_spare_list.sh`
rewrites updated_at with microsecond timestamps on every
change, and the 088 run's exact timestamp is unknowable.
The list was rebuilt from the best records:

- **Entry values:** `safe-free/spare/SPARE_LIST.example.json`
  (all 7 entries, all 10 fields — the v2 template) + the
  remediator notes addendum from the live record ("Deleted
  ~16:20Z by lost-tech-phase4-wave2 lane (ledger seq 16011);
  rebuilt by the fix lane Nov 20.").
- **130 reconciliation applied:** remediator rebuild_cmd =
  the 116 command; OQ-1 rebuild_cmd = the 122 command.
- **117 hashes populated:** remediator rebuild_inputs_hash
  3973e477… + output_hash 326e60c3… (verified at 117).
  All other hashes stay UNKNOWN (no provenance exists).
- **Format:** `json.dump(indent=2, sort_keys=True)` —
  the example file's format. updated_at = recovery time,
  updated_by = luci.
- **Write:** temp file + `cp` to the live path (NOT
  os.replace — /tmp is tmpfs, cross-device replace fails
  with EXDEV; the first recovery attempt died on exactly
  this and, worse, the follow-on sha256 + wsign commands
  ran against the STILL-BAD file, signing it. The bad
  file's hash b86e5a85… carries a wsign manifest entry
  from that misfire — it stands in the append-only
  manifest, noted here. The recovered file was then
  copied over, re-hashed, and re-signed.)
- **Verification:** live sha 1f97ad634136ab2e…,
  `sha256sum -c` OK, verifier ALLOW, schema valid, wrapper
  `--verify-spare-list` ALLOW + dry-run on fed-tools DENY
  exit 1. Ledger seq 40 SPARE_LIST_UPGRADE_V2 records the
  recovery (new sha 1f97ad63; old good sha 3b45d136
  superseded). Chain OK at 40 entries.

## Evidence
- Bad file preserved verbatim:
  `safe-free/tests/evidence-fake-spare-list-130.json`
  (1099 bytes, the executor's list).
- This document. Main-ledger entry for SF-INC-003.
- The wsign manifest entry signing b86e5a85… (the
  recovery misfire — a signature over bad content that
  was live for ~1 minute; the file it signed no longer
  exists at that path).

## Follow-ups (not fixed here)
- The harness watches repo files, NOT the live spare list
  (same gap as SF-INC-002's ledger finding). The 131–144
  dirty-tree + write-window tasks add fetch/verify
  discipline; a live-list watchdog is still unbuilt.
- Executors must NEVER write the live spare list directly
  — `update_spare_list.sh` is the only mutation path. The
  130 executor bypassed it. The PROMPT-HEADER should say
  so explicitly (gate fix candidate).
- The 084 recovery (ledger) and this recovery (spare list)
  are the same failure mode: an executor rewriting a live
  state file from scratch instead of editing it. The MCP
  vending machine's per-call bounds (task-scoped tokens)
  are the structural fix — the safe-free driver is not
  yet migrated (Zack's question Nov 20 19:27, awaiting
  his pick on migration timing).
