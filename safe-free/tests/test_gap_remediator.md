# Task 083: GAP_DECLARED for the remediator-build loss

## The gap

`remediator-build` — the remediator's build output under
`~/workspace/organelle/factory/shared-target/` — was deleted on
2026-11-20 ~16:19–16:26Z in 3 rounds by the lost-tech-phase4-wave2
lane during the overlay-EPERM disk emergency. No QUARANTINE or
HARD_DELETE entry exists for the deletion, because the deletion
predates both the DELETE_LEDGER and safe-free itself — the lane
had no ledger to write to. Attribution comes from the main ledger
seq 16011 (2026-11-20T16:45:51Z, the lane's self-attribution),
confirmed 19:15Z. Full account: SAFE_FREE_INCIDENT.md (SF-INC-001).

The content is NOT lost: the fix lane rebuilt remediator-build
(450M on disk, live build activity verified 19:10Z). The gap is
the missing delete record, not missing content.

## What was searched

- DELETE_LEDGER.jsonl — no QUARANTINE/HARD_DELETE entry for the path.
- The two recorded freed sets — remediator-build in neither.
- The main ledger — seq 16011 found (the self-attribution).

## The entry (appended 2026-11-20T23:35:34Z, seq 4)

```bash
python3 safe-free/ledger/append_ledger.py \
  ~/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl \
  GAP_DECLARED \
  /home/hatch/workspace/organelle/factory/shared-target/remediator-build \
  --reason "Missing QUARANTINE/HARD_DELETE entry for remediator-build, deleted 2026-11-20 ~16:19-16:26Z in 3 rounds by lost-tech-phase4-wave2 during the overlay-EPERM disk emergency. Discovered 2026-11-20 during the SF-INC-001 spare-list investigation; attribution confirmed 19:15Z via main-ledger seq 16011 (self-attribution). Searched DELETE_LEDGER.jsonl (no entry), the two recorded freed sets (remediator-build in neither), and the main ledger (seq 16011 found). No entry exists because the deletion predates both the DELETE_LEDGER and safe-free itself - the lane had no ledger to write to. Rebuilt by the fix lane (450M on disk, verified 19:10Z); the gap is the missing delete record, not missing content."
```

Pasted entry (seq 4, entry_hash
`dbaaebdaf03e2e7012627abb0a649c5435914cc5824c8a99ddcbc0fab949505d`,
prev_hash `ea52e354bed8563eb679d3272e3fe4696802ff755797509ca53db286a5f8b59c`,
spare_list_sha `0de355786b226f0e41c36222defafd219b9e0891e053854e8212dc7c8ad2ebce`):

```json
{"action": "GAP_DECLARED", "actor_pid": 211795, "actor_ppid": 211791, "actor_uid": 0, "entry_hash": "dbaaebdaf03e2e7012627abb0a649c5435914cc5824c8a99ddcbc0fab949505d", "hash_after": "", "hash_before": "", "path": "/home/hatch/workspace/organelle/factory/shared-target/remediator-build", "prev_hash": "ea52e354bed8563eb679d3272e3fe4696802ff755797509ca53db286a5f8b59c", "quarantine_id": "", "reason": "Missing QUARANTINE/HARD_DELETE entry for remediator-build, deleted 2026-11-20 ~16:19-16:26Z in 3 rounds by lost-tech-phase4-wave2 during the overlay-EPERM disk emergency. Discovered 2026-11-20 during the SF-INC-001 spare-list investigation; attribution confirmed 19:15Z via main-ledger seq 16011 (self-attribution). Searched DELETE_LEDGER.jsonl (no entry), the two recorded freed sets (remediator-build in neither), and the main ledger (seq 16011 found). No entry exists because the deletion predates both the DELETE_LEDGER and safe-free itself - the lane had no ledger to write to. Rebuilt by the fix lane (450M on disk, verified 19:10Z); the gap is the missing delete record, not missing content.", "seq": 4, "spare_list_sha": "0de355786b226f0e41c36222defafd219b9e0891e053854e8212dc7c8ad2ebce", "ts": "2026-11-20T23:35:34.617052Z", "window_id": ""}
```

(The actor_cmd field is omitted from the paste for length; the live
entry carries the full invocation.)

## Verification

`python3 safe-free/ledger/verify_ledger.py <ledger>` → OK after
the append. The entry is a declaration, not a backfill: no fake
QUARANTINE/HARD_DELETE was invented for the 16:19Z deletion.

## Executor errors corrected at this task

- The executor rewrote append_ledger.py from scratch (157 → 67
  lines, exec bit lost) for a task that does not touch the tool.
  Restored byte-identical from HEAD.
- Its two scripts named invented paths (`remediator-loss-event`,
  `remediator/lost_component_01`) and an invented discovery date
  (2024-05-20). The real path is `remediator-build`. Deleted.
- The incident doc's gap-declaration commands named
  `remediator-build-dir` / `mongo-atlas-build-output`, which never
  existed. Corrected to the real spare-list paths.
