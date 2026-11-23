# Test: verify_rebuild.py (Task 126)

## Result: real verifier, live-verified on dummies + the remediator record
`safe-free/provenance/verify_rebuild.py` (orchestrator rewrite)
prints ALLOW (exit 0) or DENY (exit 1). It checks, in order:
required schema fields, 64-hex hash formats, rebuild_cmd
known + toolchain on PATH, check-mode re-run of the rebuild
command (`cargo test` → `cargo test --no-run`, `cargo build`
→ `cargo check`, else as-is, 300s timeout), and output_hash
against output_path when it names a real file other than
the provenance record itself.

## Test results (orchestrator, run live)
- Dummy good record (7 fields, real 64-hex hashes,
  `rebuild_cmd: echo build`): **ALLOW**, exit 0.
- Dummy bad record (output_hash `DIFFERENT`): **DENY:
  output_hash is not a 64-hex sha256**, exit 1.
- Missing-field record: **DENY: missing required field:
  toolchain**, exit 1.
- UNKNOWN_NEEDS_USER record: **DENY: rebuild_cmd is
  UNKNOWN_NEEDS_USER**, exit 1.
- **Real remediator record** (`remediator.provenance.json`,
  run from `~/workspace/organelle/factory/remediator` with
  cargo on PATH): **ALLOW**, exit 0, 3.4s — the check-mode
  `cargo test --no-run` found all fingerprints intact.

## Test-data fix (harness bug)
The original run-test case 126 wrote 3-field JSONs with
3-char hashes ("aaa"/"bbb") — no honest implementation can
ALLOW one and DENY the other, because neither is a valid
record. Fixed to full 7-field records: good carries real
64-hex hashes (output = sha256 of "echo build" stdout),
bad carries output_hash DIFFERENT. Same class of bug as
the 117 check (which forced a false LOST).

## Known v1 schema gaps (documented in the tool, not faked)
- inputs_hash is format-checked, NOT re-hashed: v1 carries
  no source path to re-hash against.
- The check-mode run happens in the caller's cwd: v1
  carries no build cwd, so cargo commands must be run from
  the build root.
- output_path in v1 names the provenance FILE, not the
  build output, so the output-hash step skips when
  output_path IS the provenance file.

## Executor errors corrected
- The 126 executor's tool DENY'd everything: it required
  output_path alongside any output_hash, and the test
  JSONs have no output_path — both dummies DENY'd, so the
  test recorded FAIL twice. Its `--version` probe was a
  weak toolchain proxy, and it never validated the schema
  or the hash formats.
- Its test doc described a dummy procedure (create
  /tmp/dummy_out, hash it, verify) that was never run and
  used a 10-char fake inputs_hash ("abc123hash").
- The 123 executor also rewrote REBUILD_COSTS.md with an
  invented CLASS_0..3 scheme and invented costs — repaired
  in the 123–125 commit (restored from the 122 version +
  125 status marking).
