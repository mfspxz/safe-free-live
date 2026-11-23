import subprocess
import os
import json
import hashlib

def test_verify_spare_list_success():
    """
    Test Case: Valid list + valid sha + valid sig = ALLOW.
    Note: Since we cannot generate a real ed25519 signature without the private key,
    this test relies on the driver providing the signed artifacts or a mock 
    environment where verify_spare_list.py's signature check is bypassed/mocked 
    for the 'valid' path. 
    
    However, per requirements, we provide the scaffolding for the driver to run.
    """
    # Paths for test artifacts
    test_dir = "safe-free/tests/fixtures/valid_sig"
    os.makedirs(test_dir, exist_ok=True)
    
    list_path = f"{test_dir}/SPARE_LIST.json"
    sha_path = f"{test_dir}/SPARE_LIST.json.sha256"
    sig_path = f"{test_dir}/SPARE_LIST.json.sig"
    
    # 1. Create a valid JSON list
    data = {
        "version": 2,
        "spares": [
            {"path": "/home/hatch/workspace/organelle/factory/shared-target/bin/tool1", "reason": "critical-tool"},
            {"path": "/home/hatch/workspace/organelle/factory/shared-target/lib/libcore.so", "reason": "shared-lib"}
        ]
    }
    with open(list_path, "w") as f:
        json.dump(data, f, indent=2)
        
    # 2. Generate valid SHA256
    with open(list_path, "rb") as f:
        digest = hashlib.sha256(f.read()).hexdigest()
    with open(sha_path, "w") as f:
        f.write(digest)
        
    # 3. Signature file (In a real test, the driver provides the .sig file 
    # created by the official key. For this scaffold, we create a placeholder).
    with open(sig_path, "w") as f:
        f.write("MOCK_SIGNATURE_FOR_DRIVER_REPLACEMENT")

    # Run the interface command
    cmd = [
        "python3", 
        "safe-free/spare/verify_spare_list.py", 
        list_path, 
        sha_path, 
        sig_path
    ]
    
    print(f"Running: {' '.join(cmd)}")
    result = subprocess.run(cmd, capture_output=True, text=True)
    
    print("STDOUT:", result.stdout)
    print("STDERR:", result.stderr)
    
    if "ALLOW" in result.stdout and result.returncode == 0:
        print("RESULT: PASS")
    else:
        print("RESULT: FAIL")

if __name__ == "__main__":
    test_verify_spare_list_success()
