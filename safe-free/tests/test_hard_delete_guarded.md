# Test: Guarded Hard Delete (task 049)

## Objective
Verify that `--hard-delete --from-quarantine <id>` deletes ONLY
after the TTL gate (047) + both re-checks (048) pass, via the single
guarded invocation in `do_hard_delete()`, and that every guard HALTs
on a bad path. The HARD_DELETE ledger entry is task 050's job — 049
prints a machine-readable `HARD_DELETE <ts> path=<path>` record line.

## Guards (in order)
1. Non-empty (`test -n` — the HN empty-var bug).
2. Not `/`.
3. Directly under ~/workspace/quarantine/ (prefix + dirname check).
4. Exists.
5. Not a symlink.
6. Is a directory.
After the delete, the path must be gone or it HALTs. The literal
delete command appears exactly once in the wrapper (at the
invocation, never in comments) — `grep -c 'rm -rf' = 1`.

## Test cases
1. **End-to-end (old UNKNOWN, TTL met, re-checks pass)** -> EXPECT
   dir gone + record line + SUCCESS.
2. **Empty path** -> EXPECT HALT (guard test via sourced function).
3. **`/`** -> EXPECT HALT.
4. **Outside quarantine (`/tmp/foo`)** -> EXPECT HALT.
5. **Nested (`quarantine/<id>/sub`)** -> EXPECT HALT.
6. **Nonexistent under quarantine** -> EXPECT HALT.
7. **Symlink under quarantine** -> EXPECT HALT, target survives.
8. **Regular file under quarantine** -> EXPECT HALT.
9. **Count check** -> EXPECT exactly one `rm -rf` in the wrapper.

Guard cases call `do_hard_delete()` directly in a subshell after
sourcing the wrapper with `--help` (the --hard-delete flow cannot
reach the guards with bad paths — check_ttl's id validation blocks
them first). Pass a dummy id as the second argument
(`do_hard_delete "$path" "20261110_100000_dummy_00000000"`) — the
guards fire before the id is used.

## Test output (driver-appended)
