import json
import sys
import subprocess
import hashlib
import os
from datetime import datetime
import getpass

def record_provenance(output_json_path, source_commit, toolchain, inputs_hash, output_hash, rebuild_cmd):
    """
    Records provenance for a build artifact and appends a REBUILD entry to the ledger.
    """
    # 1. Write the provenance JSON file
    # Added rebuilt_at and builder as required by the schema
    provenance_data = {
        "output_path": output_json_path,
        "source_commit": source_commit,
        "toolchain": toolchain,
        "inputs_hash": inputs_hash,
        "output_hash": output_hash,
        "rebuild_cmd": rebuild_cmd,
        "rebuilt_at": datetime.utcnow().isoformat() + "Z",
        "builder": getpass.getuser()
    }

    temp_path = f"{output_json_path}.tmp"
    with open(temp_path, 'w') as f:
        json.dump(provenance_data, f, indent=2)
    os.rename(temp_path, output_json_path)

    # 2. Append REBUILD entry to the ledger.
    # Absolute tool path (derived from this file's location) — the
    # script must work from any CWD, not only the repo root.
    repo_root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    append_ledger = os.path.join(repo_root, "safe-free", "ledger", "append_ledger.py")
    ledger_path = "/home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl"
    
    # Construct arguments for append_ledger.py
    # ACTION: REBUILD
    # path: output_json_path
    # reason: "rebuild_cmd: {rebuild_cmd}, output_hash: {output_hash}, inputs_hash: {inputs_hash}"
    reason = f"rebuild_cmd: {rebuild_cmd}, output_hash: {output_hash}, inputs_hash: {inputs_hash}"
    
    try:
        subprocess.run([
            sys.executable,
            append_ledger,
            ledger_path,
            "REBUILD",
            output_json_path,
            "--reason", reason
        ], check=True)
    except subprocess.CalledProcessError as e:
        print(f"Failed to append REBUILD entry to ledger: {e}")
        sys.exit(1)

if __name__ == "__main__":
    if len(sys.argv) != 7:
        print("Usage: python3 record_provenance.py <output.json> <source-commit> <toolchain> <inputs-hash> <output-hash> <rebuild-cmd>")
        sys.exit(1)
    
    record_provenance(
        sys.argv[1], 
        sys.argv[2], 
        sys.argv[3], 
        sys.argv[4], 
        sys.argv[5], 
        sys.argv[6]
    )
