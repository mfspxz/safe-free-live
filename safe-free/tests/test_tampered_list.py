import subprocess
import json
import os
import hashlib

def test_tampered_list():
    """
    Test that a tampered spare list (modified path) with an old SHA256
    results in a DENY from verify_spare_list.py.
    """
    # Setup temporary test files
    list_file = "test_spare_list.json"
    sha_file = "test_spare_list.sha256"
    sig_file = "test_spare_list.sig"
    
    original_data = {
        "version": 2,
        "spares": [
            {"path": "/home/hatch/workspace/organelle/factory/shared-target/bin/tool1", "hash": "abc123hash"},
            {"path": "/home/hatch/workspace/organelle/factory/shared-target/lib/lib1.so", "hash": "def456hash"}
        ]
    }
    
    # 1. Create original file and compute its SHA256
    with open(list_file, "w") as f:
        json.dump(original_data, f)
    
    with open(list_file, "rb") as f:
        digest = hashlib.sha256(f.read()).hexdigest()
    
    with open(sha_file, "w") as f:
        f.write(f"{digest}  {list_file}")
        
    # Create a dummy signature file (the script checks existence/format, 
    # but we are testing the SHA mismatch first)
    with open(sig_file, "w") as f:
        f.write("DUMMY_SIGNATURE")

    # 2. Tamper with the list: change one character in a path
    tampered_data = original_data.copy()
    tampered_data["spares"] = [
        {"path": "/home/hatch/workspace/organelle/factory/shared-target/bin/tool2", "hash": "abc123hash"},
        {"path": "/home/hatch/workspace/organelle/factory/shared-target/lib/lib1.so", "hash": "def456hash"}
    ]
    with open(list_file, "w") as f:
        json.dump(tampered_data, f)

    # 3. Run verification
    # We expect DENY because the file content no longer matches the SHA256 file
    result = subprocess.run(
        ["python3", "safe-free/spare/verify_spare_list.py", list_file, sha_file, sig_file],
        capture_output=True,
        text=True
    )
    
    print(result.stdout)
    print(result.stderr)
    
    # Cleanup
    for f in [list_file, sha_file, sig_file]:
        if os.path.exists(f):
            os.remove(f)

    if "DENY" in result.stdout and result.returncode == 1:
        print("TEST_RESULT: PASS")
    else:
        print("TEST_RESULT: FAIL")

if __name__ == "__main__":
    test_tampered_list()
