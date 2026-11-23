# Task 088: Wire spare-list changes to the ledger

## The mechanism

`safe-free/spare/update_spare_list.sh` is the ONLY way to change
the spare list. Every change is verified, signed, and ledgered,
or it does not happen:

1. The current list must verify (ALLOW) before anything changes.
2. List + sha + sig are backed up; any later failure restores them.
3. The change is applied (add refuses duplicate paths, remove
   refuses unknown paths, upgrade needs an integer version).
4. sha256 recomputed + list re-signed with pl wsign.
5. The NEW list must verify (ALLOW).
6. The ledger entry is appended via append_ledger.py
   (SPARE_LIST_ADD / SPARE_LIST_REMOVE / SPARE_LIST_UPGRADE_V2).
   A ledger failure restores the list too — no spare change
   without a ledger entry.

```bash
update_spare_list.sh add <entry-json-file> [--reason R]
update_spare_list.sh remove <path> [--reason R]
update_spare_list.sh upgrade <schema-version> [--reason R]
```

The ledger entry's path is the entry's path for add/remove, the
list itself for upgrade. `SAFE_FREE_SHARED_TARGET` points the
script at a copied root for testing — the ledger follows the
root, so a test root never touches the live ledger.

## Driver test (run-test.sh, case 088)

The driver test does one real add + one real remove against the
LIVE list, with real re-signing and real ledger appends:

- added a test entry (owner run-test-088), re-signed → ledger
  seq 7 SPARE_LIST_ADD
- removed the test entry, re-signed → ledger seq 8 SPARE_LIST_REMOVE
- live list verified after: 7 entries, no test entry, verifier ALLOW
- live ledger chain verifies OK at 8 entries

`run-test 088: PASS`.

## Script test (orchestrator, temp root)

The script itself was tested against a copied root (list + ledger
copied to a temp dir, `SAFE_FREE_SHARED_TARGET` pointed at it):

- add → entry present (8 entries), SPARE_LIST_ADD with the entry
  path, chain OK
- duplicate add → DENY, list unchanged, backup restored
- remove → entry gone (7 entries), SPARE_LIST_REMOVE ledgered
- remove unknown path → DENY, backup restored
- upgrade with a non-integer version → DENY, backup restored
- live files untouched (ledger still 8 lines, chain OK); the temp
  root was deleted after the test

## Executor errors corrected at this task

- The executor rewrote verify_spare_list.py from scratch (221 →
  57 lines), gutting the real Ed25519 verifier. The regression
  guard caught it via the 023 check. Restored byte-identical
  from HEAD (sha 65eb4085).
- Its update_spare_list.sh was a fake: it copied the list to a
  temp file, printed "Adding..." without changing anything, moved
  the unchanged copy back, then appended a ledger entry claiming
  the change happened — a ledger entry for an action that did NOT
  happen. Never re-signed, never verified. Deleted and replaced
  with the real script above.
