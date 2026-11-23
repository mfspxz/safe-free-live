# Test: Mongo-Atlas Rebuild Verification (Task 121)

## Result: PENDING — no rebuild has run, no baseline exists
The rebuild is PREP ONLY at task 120; the write window has
not opened. There is no output to verify and no expected
hash to match — the pre-deletion output hash was never
recorded anywhere. The pending status is recorded in
`safe-free/provenance/mongo-atlas-rebuild.md` (§ Rebuild
verification).

## What happens after the rebuild (procedure, not yet run)
1. Compute inputs_hash (source tree hash, the 117 method)
   + output_hash (tree hash of the rebuilt output).
2. Record both via `record_provenance.py` — the new
   output_hash becomes the NEW baseline (task 121's second
   branch) and the tool appends the REBUILD ledger entry.
3. `verify_rebuild.py` (task 126) verifies inputs_hash
   still matches + output_hash if present. Returns
   ALLOW/DENY.
4. If a future hash differs from the baseline, do NOT claim
   identical — record the difference and investigate.

## Executor errors corrected
- The 121 executor wrote a 6-step dummy procedure (create
  dummy, baseline, verify, modify, verify-fails, re-baseline)
  but ran NONE of it — the doc had no test output, and the
  PENDING status was never recorded in the rebuild doc, so
  the check failed twice.
- It gutted `record_provenance.py` (dropped the 115
  rebuilt_at/builder fields again) — restored byte-identical
  from HEAD.
- It left a FAKE `verify_rebuild.py` that printed ALLOW for
  any JSON containing an output_hash, without hashing
  anything on disk. Deleted; task 126 builds the real one.
