# Signing Key Location

## Security Policy
The private signing key used to sign `SPARE_LIST.json` MUST NEVER be
committed to any git repository. This document records the key's PATH
only — never the key itself.

## Key Storage
The key lives OUTSIDE every repo, on this VM only:

**Private key path:** `~/workspace/keys/WSIG_KEY` (mode 600, Ed25519 —
the `pl wsign` work-signing key; the same key signs all safe-free
deliverables and the spare list)

**Public key path:** `~/workspace/proof-ledger/WSIG_PUBKEY` (published
for verification; `verify_spare_list.py` reads it to verify signatures)

There is no `.pem` key file and no `~/.safe-free/keys/` directory — any
document claiming those paths is wrong.

## Rotation Procedure
If the key is ever committed to a repository or suspected of compromise:
1. Generate a new key pair OUTSIDE every repo (Zack's action — the
   secret freeze holds; agents never rotate keys independently).
2. Re-sign the current `SPARE_LIST.json` with the new key.
3. Log a rotation entry in the ledger (its own entry — not
   `SPARE_LIST_UPGRADE_V2`, which is the v2-upgrade action).
4. Record the rotation in `SAFE_FREE_INCIDENT.md`.

## Verification
`safe-free/spare/verify_spare_list.py` verifies the list's Ed25519
signature against the public key above. A signature made by any other
key is DENY.
