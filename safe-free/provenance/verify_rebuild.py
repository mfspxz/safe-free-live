#!/usr/bin/env python3
"""verify_rebuild.py — verify a provenance record is still valid.

Usage: verify_rebuild.py <provenance.json>
Prints ALLOW (exit 0) or DENY: <reason> (exit 1).

What it verifies, in order:
  1. The JSON loads and carries every field the provenance
     schema requires (source_commit, toolchain, inputs_hash,
     output_hash, rebuild_cmd, rebuilt_at, builder).
  2. inputs_hash and output_hash are 64 lowercase hex
     (a real sha256, not a placeholder like DIFFERENT or LOST).
  3. rebuild_cmd is known (not UNKNOWN_NEEDS_USER) and its
     first executable resolves in PATH.
  4. The rebuild command re-runs in CHECK mode: a cargo test
     command becomes `cargo test --no-run` (compile only, no
     test execution); a cargo build command becomes `cargo
     check`; anything else runs as-is with a 300s timeout.
     Nonzero exit or timeout -> DENY.
  5. If output_path names an existing file OTHER than the
     provenance file itself, its sha256 must equal
     output_hash.

Known v1 schema gaps (documented, not faked):
  - inputs_hash is format-checked, NOT re-hashed: the v1
    schema carries no source path, so there is nothing to
    re-hash against. Full input re-hashing needs a schema
    field naming the source tree.
  - The check-mode run happens in the CURRENT working
    directory: the v1 schema carries no build cwd, so for
    cargo commands the caller must run this tool from the
    build root (e.g. ~/workspace/organelle/factory/
    remediator for the remediator record).
  - output_path in v1 names the provenance FILE, not the
    build output, so step 5 skips when output_path IS the
    provenance file. Output-hash verification against the
    real output needs a schema field naming the output.
"""
import json
import re
import shutil
import subprocess
import sys

REQUIRED_FIELDS = (
    "source_commit",
    "toolchain",
    "inputs_hash",
    "output_hash",
    "rebuild_cmd",
    "rebuilt_at",
    "builder",
)
HEX64 = re.compile(r"^[0-9a-f]{64}$")
CHECK_TIMEOUT_SECS = 300


def deny(reason):
    print(f"DENY: {reason}")
    sys.exit(1)


def first_executable(cmd):
    """First token of cmd that is not an env assignment."""
    for token in cmd.split():
        if "=" in token and not token.startswith("="):
            continue
        return token
    return None


def check_command(cmd):
    """Map a rebuild command to its check-mode form."""
    if "cargo test" in cmd:
        return cmd.replace("cargo test", "cargo test --no-run", 1)
    if "cargo build" in cmd:
        return cmd.replace("cargo build", "cargo check", 1)
    return cmd


def sha256_file(path):
    import hashlib

    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(65536), b""):
            h.update(block)
    return h.hexdigest()


def main():
    if len(sys.argv) != 2:
        print("Usage: verify_rebuild.py <provenance.json>")
        sys.exit(1)
    prov_path = sys.argv[1]
    try:
        with open(prov_path) as f:
            data = json.load(f)
    except Exception as e:
        deny(f"could not read provenance file: {e}")
    if not isinstance(data, dict):
        deny("provenance file is not a JSON object")

    for field in REQUIRED_FIELDS:
        if not data.get(field):
            deny(f"missing required field: {field}")
    for field in ("inputs_hash", "output_hash"):
        if not HEX64.match(str(data[field])):
            deny(f"{field} is not a 64-hex sha256: {data[field]!r}")

    cmd = str(data["rebuild_cmd"])
    if cmd == "UNKNOWN_NEEDS_USER":
        deny("rebuild_cmd is UNKNOWN_NEEDS_USER")
    exe = first_executable(cmd)
    if not exe or not shutil.which(exe):
        deny(f"rebuild toolchain not found in PATH: {exe}")

    check_cmd = check_command(cmd)
    try:
        proc = subprocess.run(
            check_cmd,
            shell=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            timeout=CHECK_TIMEOUT_SECS,
        )
    except subprocess.TimeoutExpired:
        deny(f"check-mode rebuild timed out after {CHECK_TIMEOUT_SECS}s: {check_cmd}")
    if proc.returncode != 0:
        deny(f"check-mode rebuild failed (exit {proc.returncode}): {check_cmd}")

    output_path = data.get("output_path")
    if output_path and output_path != prov_path:
        try:
            current = sha256_file(output_path)
        except OSError as e:
            deny(f"cannot hash output_path {output_path}: {e}")
        if current != data["output_hash"]:
            deny(
                f"output hash mismatch: expected {data['output_hash']}, "
                f"got {current}"
            )

    print("ALLOW")
    sys.exit(0)


if __name__ == "__main__":
    main()
