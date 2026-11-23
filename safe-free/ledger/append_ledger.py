#!/usr/bin/env python3
"""append_ledger.py — append one entry to the safe-free DELETE_LEDGER.jsonl.

Spec D (task 077 schema), canonical format (task 046): entry_hash =
sha256 over json.dumps(entry-minus-entry_hash, sort_keys=True,
separators=(',', ':')); the written line is json.dumps(entry,
sort_keys=True). seq = last seq + 1 (genesis 1). Appends with
os.O_APPEND only — no edit, no truncate, ever.

The wrapper's inline appends (ledger_append_quarantine /
ledger_append_hard_delete) and the task-070 test's inline RESTORE
append compute entry_hash identically; this tool MUST keep computing
it the same way or the chain breaks at the seam. The 071-095 gate
verifies the chain across the seam (append via this tool to a COPY
of the live ledger, verify the full chain).

Fail-closed: unknown action, missing --quarantine-id on
QUARANTINE/HARD_DELETE, malformed spare sha, corrupt last line, or
a missing spare list all exit nonzero WITHOUT appending.
"""
import argparse
import hashlib
import json
import os
import re
import sys
from datetime import datetime, timezone

ACTIONS = {
    "QUARANTINE", "HARD_DELETE", "SPARE_DENY", "SPARE_VERIFY_FAIL",
    "GAP_DECLARED", "SNAPSHOT", "REBUILD", "RESTORE",
    "SPARE_LIST_ADD", "SPARE_LIST_REMOVE", "SPARE_LIST_UPGRADE_V2",
    # Task 106: chattr +i/+a (protect) and -i/-a (unprotect) events.
    # These are filesystem-attribute changes, NOT snapshots — the
    # 106 executor logged them as SNAPSHOT, which is wrong data.
    "CHATTR_PROTECT", "CHATTR_UNPROTECT",
    # Task 111 (gate fix): read-only bind mount / unmount events.
    # The 111 executor logged these as QUARANTINE / RESTORE —
    # also wrong data. A mount is not a quarantine.
    "MOUNT_PROTECT", "MOUNT_UNPROTECT",
}
GENESIS = "0" * 64
SHA_RE = re.compile(r"^[a-f0-9]{64}$")


def read_last(ledger_file):
    """Return (prev_hash, next_seq). Genesis when the file is missing
    or empty. Exits nonzero, loudly, when the last line is corrupt —
    fail-closed: no append on a broken chain."""
    if not os.path.exists(ledger_file) or os.path.getsize(ledger_file) == 0:
        return GENESIS, 1
    with open(ledger_file, "rb") as f:
        data = f.read()
    lines = [ln for ln in data.split(b"\n") if ln.strip()]
    if not lines:
        return GENESIS, 1
    try:
        last = json.loads(lines[-1].decode("utf-8"))
        prev = last["entry_hash"]
        seq = int(last["seq"]) + 1
    except (ValueError, KeyError, TypeError) as exc:
        print(f"LEDGER_CHAIN_BREAK: ledger {ledger_file} last line is corrupt, "
              f"DENY further deletes until manual review: {exc}", file=sys.stderr)
        sys.exit(1)
    if not isinstance(prev, str) or not SHA_RE.match(prev):
        print(f"LEDGER_CHAIN_BREAK: ledger {ledger_file} last entry_hash is "
              f"malformed, DENY further deletes until manual review", file=sys.stderr)
        sys.exit(1)
    return prev, seq


def spare_sha_for(ledger_file, given):
    """The spare-list sha for this entry: the --spare-list-sha flag
    when given, else the sha256 of the SPARE_LIST.json sitting next
    to the ledger file (ledger and spare list are siblings at the
    shared-target root). Missing both = fail-closed, no append."""
    if given:
        if not SHA_RE.match(given):
            print("DENY: --spare-list-sha must be 64 lowercase hex",
                  file=sys.stderr)
            sys.exit(1)
        return given
    sibling = os.path.join(os.path.dirname(os.path.abspath(ledger_file)),
                           "SPARE_LIST.json")
    if not os.path.exists(sibling):
        print(f"DENY: no --spare-list-sha given and no SPARE_LIST.json "
              f"next to {ledger_file}", file=sys.stderr)
        sys.exit(1)
    with open(sibling, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def main():
    parser = argparse.ArgumentParser(
        description="Append one entry to the safe-free delete ledger.")
    parser.add_argument("ledger_file",
                        help="Path to DELETE_LEDGER.jsonl")
    parser.add_argument("action", help="One of: " + ", ".join(sorted(ACTIONS)))
    parser.add_argument("path", help="The target filesystem path")
    parser.add_argument("--reason", default="",
                        help="Justification for the action")
    parser.add_argument("--quarantine-id", default="",
                        help="Quarantine id (required for QUARANTINE and "
                             "HARD_DELETE)")
    parser.add_argument("--hash-before", default="",
                        help="SHA-256 of the target before the action")
    parser.add_argument("--hash-after", default="",
                        help="SHA-256 of the target after the action")
    parser.add_argument("--window-id", default="",
                        help="Write-window id")
    parser.add_argument("--spare-list-sha", default="",
                        help="SHA-256 of SPARE_LIST.json (default: the "
                             "SPARE_LIST.json next to the ledger file)")
    parser.add_argument("--approver", default="",
                        help="Approver of a hard delete (task 050 extra "
                             "field; included only when given)")
    args = parser.parse_args()

    if args.action not in ACTIONS:
        print(f"DENY: unknown action {args.action!r}; must be one of "
              f"{sorted(ACTIONS)}", file=sys.stderr)
        sys.exit(1)
    if args.action in ("QUARANTINE", "HARD_DELETE") and not args.quarantine_id:
        print(f"DENY: {args.action} requires --quarantine-id",
              file=sys.stderr)
        sys.exit(1)

    prev, seq = read_last(args.ledger_file)
    ssha = spare_sha_for(args.ledger_file, args.spare_list_sha)

    entry = {
        "ts": datetime.now(timezone.utc).isoformat().replace("+00:00", "Z"),
        "seq": seq,
        "prev_hash": prev,
        "actor_uid": os.getuid(),
        "actor_pid": os.getpid(),
        "actor_ppid": os.getppid(),
        "actor_cmd": " ".join(sys.argv),
        "action": args.action,
        "path": args.path,
        "hash_before": args.hash_before,
        "hash_after": args.hash_after,
        "quarantine_id": args.quarantine_id,
        "reason": args.reason,
        "window_id": args.window_id,
        "spare_list_sha": ssha,
    }
    if args.approver:
        entry["approver"] = args.approver
    entry["entry_hash"] = hashlib.sha256(
        json.dumps(entry, sort_keys=True, separators=(",", ":")).encode()
    ).hexdigest()

    line = json.dumps(entry, sort_keys=True) + "\n"
    fd = os.open(args.ledger_file,
                 os.O_APPEND | os.O_CREAT | os.O_WRONLY, 0o644)
    try:
        os.write(fd, line.encode("utf-8"))
    finally:
        os.close(fd)
    print(f"ledger seq {seq}")


if __name__ == "__main__":
    main()
