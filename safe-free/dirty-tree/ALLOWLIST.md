# Dirty Tree Allowlist

This document defines the files that may be dirty
(uncommitted) in the programme/driver repo without
triggering a driver halt during the `resume-driver.sh`
check (check 0) or the driver's own halt guard.

## Current Status
NO ALLOWLIST — halt on any dirty file.

## Rules
1. The spare list (`SPARE_LIST.json` + .sha256 + .sig at
   the shared-target root) is NEVER on the allowlist; it is
   verified via signature and hash at runtime, never copied
   into the driver repo (tasks 132, 133, 140).
2. Any entry added here must include the absolute path and
   a technical justification.
3. The dirty-tree check is on the PROGRAMME repo (this
   repo's `git status --porcelain`). It does NOT watch the
   shared-target — that lives in a different repo (the
   factory repo) and is governed by spare-list verification,
   not by this allowlist.

## Executor error corrected
The 141 version's rule 3 claimed resume-driver.sh treats
modifications "in the shared-target" as a FAIL — wrong
repo. Corrected at the 131–144 gate.
