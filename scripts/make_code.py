"""Make license codes and fingerprints for PhotoForge Setup.

Usage:
    python scripts/make_code.py                       # bundle code: LPB-XXXX-...
    python scripts/make_code.py --product lightcraft  # LightCraft code: LTC-XXXX-...
    python scripts/make_code.py --product photocraft  # PhotoCraft code: PTC-XXXX-...
    python scripts/make_code.py LPB-XXXX-...          # hash an existing bundle code

The installer (installer/Sources/LicenseConfig.swift) stores only the SHA-256
fingerprint of each code. Capitals, spaces, and dashes do not matter.
"""
import argparse
import hashlib
import secrets
import sys

ALPHABET = "ABCDEFGHJKMNPQRSTUVWXYZ23456789"  # no 0, 1, I, L, O
GROUPS = 4
GROUP_SIZE = 4

PRODUCTS = {
    "bundle": ("LPB", "bundleHash"),
    "lightcraft": ("LTC", "lightCraftHash"),
    "photocraft": ("PTC", "photoCraftHash"),
}


def normalize(code: str) -> str:
    return "".join(ch for ch in code.upper() if ch.isalnum())


def fingerprint(code: str) -> str:
    return hashlib.sha256(normalize(code).encode("utf-8")).hexdigest()


def new_code(prefix: str) -> str:
    raw = "".join(secrets.choice(ALPHABET) for _ in range(GROUPS * GROUP_SIZE))
    groups = [raw[i:i + GROUP_SIZE] for i in range(0, len(raw), GROUP_SIZE)]
    return prefix + "-" + "-".join(groups)


def main() -> None:
    parser = argparse.ArgumentParser(description="Make a license code and its fingerprint.")
    parser.add_argument("code", nargs="?", help="an existing code to hash (optional)")
    parser.add_argument(
        "--product",
        choices=sorted(PRODUCTS),
        default="bundle",
        help="which license the code unlocks (default: bundle)",
    )
    args = parser.parse_args()

    prefix, swift_name = PRODUCTS[args.product]
    code = args.code if args.code else new_code(prefix)
    print("Product      :", args.product)
    print("License code :", code)
    print("Fingerprint  :", fingerprint(code))
    print("Swift value  :")
    print('    static let %s = "%s"' % (swift_name, fingerprint(code)))


if __name__ == "__main__":
    main()
