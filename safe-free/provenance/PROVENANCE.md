# Provenance Requirements for Build Outputs

To prevent the accidental deletion of critical build artifacts and to ensure the integrity of the rebuild process, every build output stored in the shared-target must be accompanied by a provenance record.

## 1. Required Metadata
Any file or directory designated as a "build output" must have a corresponding provenance JSON file (generated via `record_provenance.py`) containing the following fields. Field names are UNDERSCORED — they match the keys `record_provenance.py` actually writes (the 113 executor's draft used hyphenated names, which match nothing in the tool):

- **source_commit**: The exact Git commit hash of the source code used to produce the output.
- **toolchain**: The version and identity of the compiler, linker, or build tool used (e.g., `gcc-12.2.0`, `llvm-15`).
- **inputs_hash**: A deterministic hash (SHA-256) of all input files, configuration files, and environment variables that influenced the build.
- **output_hash**: A deterministic hash (SHA-256) of the resulting build artifact.
- **rebuild_cmd**: The exact command required to reproduce the output from the source commit and toolchain.
- **rebuilt_at**: UTC ISO timestamp of the build (added by the task 115 schema).
- **builder**: Who/what performed the build (added by the task 115 schema).

The provenance FILE is the JSON file itself (`<path>.provenance.json`) — its path is not a field inside it. The full schema lives in `provenance/provenance.schema.json` (task 115).

## 2. Trust Model
- **Verified**: An output is considered "Verified" if a provenance file exists, the `output_hash` matches the current file on disk, and the `rebuild_cmd` is documented and valid.
- **Unverified**: Any output lacking a provenance record, or having a mismatching hash, is treated as **UNVERIFIED**.

## 3. Impact on Safe-Free Workflow
- **Trust Claims**: If an artifact is UNVERIFIED, any claim regarding its "rebuild time" or "cost" is ignored. The system will not trust the claim that the artifact is easily reproducible.
- **Deletion Risk**: Unverified artifacts are treated with higher suspicion during the safe-free process. While they are still subject to the quarantine-first rule, the lack of provenance means there is no guaranteed path to reproduction if a hard-delete occurs.
- **Rebuild Provenance**: When an artifact is rebuilt to replace a quarantined item, the new output must be recorded using `record_provenance.py` to transition from UNVERIFIED to Verified.

## 4. Tooling
The provenance lifecycle is managed by:
- `python3 safe-free/provenance/record_provenance.py`: Creates the provenance JSON and appends a `REBUILD` entry to the `DELETE_LEDGER.jsonl`.
- `python3 safe-free/provenance/verify_rebuild.py`: Validates that a rebuild output matches the recorded provenance hashes. PENDING — lands at task 126, does not exist yet.
