# Dirty Tree Rule

## Policy
The `safe-free` driver enforces a strict **Zero-Dirty-Tree** policy. If the repository root contains any uncommitted changes, the driver must HALT immediately.

## Rule Definition
A "Dirty Tree" is defined as any non-empty output from:
`git status --porcelain`

This includes:
- Modified tracked files.
- Untracked files (unless explicitly ignored by `.gitignore`).
- Staged changes (index).
- Deleted files.

## Driver Halt Logic
The `resume-driver.sh` script and the `safe-free` wrapper must perform this check before any operation.

**Logic:**
1. Run `git status --porcelain`.
2. If the output is not empty:
   - Print `FAIL: Dirty tree detected. Commit changes before proceeding.`
   - Exit with code `1`.
3. If output is empty:
   - Proceed to subsequent checks (Spare List, Auditd, Ledger).

## Special Case: Spare-List Mirror
The `SPARE_LIST.json` and `SPARE-LIST.md` files are located in `~/workspace/organelle/factory/shared-target/` (outside the programme repo). However, any local mirrors, temporary copies, or configuration files within the repo root that are not ignored will trip this halt. 

Users must ensure the working directory is pristine.

## Enforcement
This is a hard-stop safety check to ensure that the state of the tools being used to manage deletions is exactly what is recorded in the version control system, preventing "ghost" logic or accidental configuration drifts from affecting the quarantine/delete pipeline.

## Spare-List Mirror (Task 132)

The spare-list mirror must NOT be an uncommitted file in the
driver repo. Three ways are allowed:

1. **Separate repo** — the signed spare list lives in its own
   repository, separate from the driver logic.
2. **Git worktree** — the spare-list repo is checked out via
   `git worktree` into a directory outside the driver's
   working tree.
3. **Read-only mount / fetch at runtime** — the spare list is
   fetched (and sha + signature verified) at runtime, never
   persisted as an uncommitted file in the driver repo.

**Picked: method 3 — fetch at runtime.** The driver fetches
via `safe-free/dirty-tree/fetch-spare.sh` (task 133), which
verifies sha256 + Ed25519 signature before the list is used.
This is the live mechanism: the signed list stays at the
shared-target root (the source of truth), the driver repo
stays clean, and no stale or modified copy can persist in
the repo. (The earlier "mirror SPARE-LIST.md into the driver
repo" plan is superseded — never commit the spare list into
the driver repo, task 140.)

## Executor note (132 repair)
The 132 executor rewrote this file from scratch (33→17
lines), dropping the entire 131 rule (HALT, the
`git status --porcelain` definition, the halt logic). The
131 version was restored byte-identical from HEAD and the
132 section appended. The executor's 132 content itself was
sound (all 3 ways listed, method 3 picked) and is preserved
above. Also fixed in this repair: the 131 halt message said
"Commit or stash" — `git stash` is a forbidden op in this
workspace (it parks work where resets lose it), so the
message now says "Commit changes".
