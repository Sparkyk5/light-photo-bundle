"""Make a license code and the fingerprint that goes into the installer.

Usage:
    python scripts/make_code.py              # make a new random code
    python scripts/make_code.py LPB-XXXX-... # hash a code you already have

The installer (installer/Sources/LicenseConfig.swift) stores only the SHA-256
fingerprint. Capitals, spaces, and dashes do not matter.
"""
import hashlib
import secrets
import sys

ALPHABET = "ABCDEFGHJKMNPQRSTUVWXYZ23456789"  # no 0, 1, I, L, O
PREFIX = "LPB"
GROUPS = 4
GROUP_SIZE = 4


def normalize(code: str) -> str:
    return "".join(ch for ch in code.upper() if ch.isalnum())


def fingerprint(code: str) -> str:
    return hashlib.sha256(normalize(code).encode("utf-8")).hexdigest()


def new_code() -> str:
    raw = "".join(secrets.choice(ALPHABET) for _ in range(GROUPS * GROUP_SIZE))
    groups = [raw[i:i + GROUP_SIZE] for i in range(0, len(raw), GROUP_SIZE)]
    return PREFIX + "-" + "-".join(groups)


def main() -> None:
    code = sys.argv[1] if len(sys.argv) > 1 else new_code()
    print("License code :", code)
    print("Fingerprint  :", fingerprint(code))
    print("Swift value  :")
    print('    static let codeHash = "%s"' % fingerprint(code))


if __name__ == "__main__":
    main()
