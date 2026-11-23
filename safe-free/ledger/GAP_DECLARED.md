# Gap Declaration Protocol

## Overview
A "Gap" occurs when a file or directory in the `shared-target` has been deleted or moved, but no corresponding entry exists in the `DELETE_LEDGER.jsonl`. Because the ledger is the source of truth for all destructive actions, any missing record is a failure of provenance.

**Strict Rule:** Never backfill fake entries. Do not invent a past event to "fix" the ledger. Instead, declare the gap formally.

## How to Declare a Gap

When a missing record is discovered, a `GAP_DECLARED` entry must be appended to the ledger using the `append_ledger.py` tool.

### Execution Command
```bash
python3 safe-free/ledger/append_ledger.py \
  /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl \
  GAP_DECLARED \
  "<path-of-missing-item>" \
  --reason "Detailed explanation of discovery and search results"
```

### Required Information for the `--reason` field
The reason string must contain the following four elements:
1. **What is missing:** The specific path and the nature of the missing record (e.g., "Missing QUARANTINE entry for /path/to/dir").
2. **When discovered:** The timestamp and the process that triggered the discovery (e.g., "Discovered 2023-10-27 during weekly audit").
3. **What was searched:** Evidence of the search for the missing record (e.g., "Searched DELETE_LEDGER.jsonl, system logs, and bash_history for 'rm' or 'mv' commands").
4. **Why no entry exists:** The hypothesized cause of the gap (e.g., "Likely deleted via manual shell command bypassing the safe-free wrapper").

## Recovery and Validation
Once a `GAP_DECLARED` entry is written:
1. Run `python3 safe-free/ledger/verify_ledger.py` to ensure the hash chain remains intact.
2. Document the gap in the `SAFE_FREE_INCIDENT.md` if the missing data was critical for rebuild provenance.
3. The gap remains in the ledger permanently as a marker of provenance failure.

## Example Entry
**Action:** `GAP_DECLARED`
**Path:** `/home/hatch/workspace/organelle/factory/shared-target/old_build_v1/`
**Reason:** "Missing QUARANTINE entry for old_build_v1. Discovered 2023-11-01 during filesystem scrub. Searched ledger and ~/.bash_history; no record found. Likely deleted by root user via direct rm -rf during emergency disk cleanup."
