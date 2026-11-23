#!/usr/bin/env python3
"""verify_ledger.py — verify the full hash chain of a DELETE_LEDGER.jsonl.

Prints OK and exits 0 when every entry checks out, else prints
"FAIL at <seq>: <reason>" and exits 1. Checks, per entry, in order:
seq runs 1..N with no gap; prev_hash equals the previous entry's
entry_hash (64 zeros for seq 1); entry_hash equals the canonical
hash of the entry minus entry_hash.

Canonical hash (tasks 046/078 — the format the wrapper's inline
appends and append_ledger.py both use): sha256 over
json.dumps(entry-minus-entry_hash, sort_keys=True,
separators=(',', ':')). The separators matter: json.dumps with
default separators produces a DIFFERENT digest for the same entry,
and a verifier that forgets them fails a good ledger at seq 1.
"""
import sys
import json
import hashlib


def calculate_hash(entry):
    """Canonical entry hash: sha256 of the entry minus entry_hash,
    json.dumps with sort_keys=True AND separators=(',', ':')."""
    data = {k: v for k, v in entry.items() if k != 'entry_hash'}
    serialized = json.dumps(data, sort_keys=True,
                            separators=(',', ':')).encode('utf-8')
    return hashlib.sha256(serialized).hexdigest()


def verify_ledger(ledger_path):
    try:
        with open(ledger_path, 'r') as f:
            lines = f.readlines()
    except FileNotFoundError:
        print(f"FAIL: Ledger file not found at {ledger_path}")
        sys.exit(1)

    prev_hash = "0" * 64  # Initial seed for the first entry
    seq_num = 0

    for line in lines:
        if not line.strip():
            continue  # blank lines are not entries
        seq_num += 1
        try:
            entry = json.loads(line.strip())
        except json.JSONDecodeError:
            print(f"FAIL at {seq_num}: Invalid JSON")
            sys.exit(1)

        # 1. Verify Sequence
        if entry.get('seq') != seq_num:
            print(f"FAIL at {seq_num}: Sequence mismatch. Expected "
                  f"{seq_num}, got {entry.get('seq')}")
            sys.exit(1)

        # 2. Verify Chain Link
        if entry.get('prev_hash') != prev_hash:
            print(f"FAIL at {seq_num}: Chain broken. Expected prev_hash "
                  f"{prev_hash}, got {entry.get('prev_hash')}")
            sys.exit(1)

        # 3. Verify Content Integrity
        actual_hash = calculate_hash(entry)
        if entry.get('entry_hash') != actual_hash:
            print(f"FAIL at {seq_num}: Hash mismatch. Content has been "
                  f"tampered with.")
            sys.exit(1)

        # Update prev_hash for next iteration
        prev_hash = entry.get('entry_hash')

    print("OK")
    sys.exit(0)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python3 verify_ledger.py <ledger-file>")
        sys.exit(1)

    verify_ledger(sys.argv[1])
