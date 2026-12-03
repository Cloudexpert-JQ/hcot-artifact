"""Create a throwaway RSA key pair (and a second, unrelated public key) for the experiments.

Uses the `cryptography` package that hcot-cli already depends on, so no OpenSSL
command-line tool is needed. Keys are for this demo only; never reuse them.
"""
import sys
from pathlib import Path

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric import rsa


def write_pair(prefix: Path):
    key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    prefix.with_name(prefix.name + "_priv.pem").write_bytes(key.private_bytes(
        serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8, serialization.NoEncryption()))
    prefix.with_name(prefix.name + "_pub.pem").write_bytes(key.public_key().public_bytes(
        serialization.Encoding.PEM, serialization.PublicFormat.SubjectPublicKeyInfo))


if __name__ == "__main__":
    out = Path(sys.argv[1] if len(sys.argv) > 1 else "work")
    out.mkdir(parents=True, exist_ok=True)
    write_pair(out / "signer")
    write_pair(out / "other")
    print(f"Keys written to {out}/ (signer_*, other_*)")
