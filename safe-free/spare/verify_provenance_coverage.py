#!/usr/bin/env python3
"""verify_provenance_coverage.py — every spare-list entry must have a
matching provenance file OR an UNKNOWN flag. No entry without either.

Usage: verify_provenance_coverage.py
Prints ALLOW (exit 0) or DENY (exit 1) with the uncovered entries.

Matching rule (identical to the driver run-test case 129): an entry
is covered by a provenance file when the first dash-segment of the
entry's basename appears in a filename under safe-free/provenance/
(e.g. remediator-build -> "remediator" matches
remediator-rebuild.md; fed-tools -> "fed" matches fed-tools.md).
An entry is covered by an UNKNOWN flag when "UNKNOWN" appears in
its notes or its rebuild_cmd is UNKNOWN_NEEDS_USER.

The spare list path honours SAFE_FREE_SPARE_LIST, like the other
safe-free tools. The provenance dir is resolved from this script's
location (safe-free/spare/ -> safe-free/provenance/).
"""
import json
import os
import sys

DEFAULT_SPARE_LIST = (
    "/home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json"
)


def main():
    spare_path = os.environ.get("SAFE_FREE_SPARE_LIST", DEFAULT_SPARE_LIST)
    prov_dir = os.path.normpath(
        os.path.join(os.path.dirname(os.path.abspath(__file__)),
                     "..", "provenance")
    )
    try:
        with open(spare_path) as f:
            data = json.load(f)
    except Exception as e:
        print(f"DENY: could not read spare list: {e}")
        sys.exit(1)
    try:
        prov_files = os.listdir(prov_dir)
    except OSError as e:
        print(f"DENY: cannot list provenance dir {prov_dir}: {e}")
        sys.exit(1)

    missing = []
    for e in data.get("entries", []):
        name = os.path.basename(e["path"].rstrip("/"))
        stem = name.split("-")[0]
        has_file = any(stem in f for f in prov_files)
        flagged = "UNKNOWN" in str(e.get("notes", "")) or (
            e.get("rebuild_cmd") == "UNKNOWN_NEEDS_USER"
        )
        if not has_file and not flagged:
            missing.append(e["path"])

    print(f"entries: {len(data.get('entries', []))}")
    print(f"missing provenance: {missing or 'none'}")
    if missing:
        print("DENY: entries without provenance file or UNKNOWN flag:")
        for m in missing:
            print(f" - {m}")
        sys.exit(1)
    print("ALLOW: every spare-list entry has provenance or an UNKNOWN flag")
    sys.exit(0)


if __name__ == "__main__":
    main()
