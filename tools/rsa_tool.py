#!/usr/bin/env python3
"""
Claude Accounts - release signing helpers (pure Python, no extra packages).

RSA-3072, PKCS#1 v1.5 signatures with SHA-256. The apps contain only the public key
and refuse any update whose version.json is not signed with the matching private key.

    python rsa_tool.py keygen <folder>      # once: creates release-key-PRIVATE.json + public-key.json
    python rsa_tool.py verify <public-key.json> <file> <file.sig>
"""
import base64
import hashlib
import json
import os
import secrets
import sys

DIGEST_INFO_SHA256 = bytes.fromhex("3031300d060960864801650304020105000420")
SMALL_PRIMES = [p for p in range(3, 2000, 2) if all(p % q for q in range(3, int(p ** 0.5) + 1, 2))]


def _is_probable_prime(n, rounds=48):
    if n < 2:
        return False
    for p in SMALL_PRIMES:
        if n % p == 0:
            return n == p
    d, r = n - 1, 0
    while d % 2 == 0:
        d //= 2
        r += 1
    for _ in range(rounds):
        a = secrets.randbelow(n - 3) + 2
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(r - 1):
            x = pow(x, 2, n)
            if x == n - 1:
                break
        else:
            return False
    return True


def _prime(bits):
    while True:
        c = secrets.randbits(bits) | (1 << (bits - 1)) | (1 << (bits - 2)) | 1
        if _is_probable_prime(c):
            return c


def keygen(bits=3072, e=65537):
    while True:
        p, q = _prime(bits // 2), _prime(bits // 2)
        if p == q:
            continue
        phi = (p - 1) * (q - 1)
        if phi % e == 0:
            continue
        n = p * q
        if n.bit_length() != bits:
            continue
        d = pow(e, -1, phi)
        return {"n": n, "e": e, "d": d, "p": p, "q": q}


def _b64int(i):
    return base64.b64encode(i.to_bytes((i.bit_length() + 7) // 8, "big")).decode()


def public_dict(key):
    return {"alg": "RSA-PKCS1v15-SHA256", "modulus": _b64int(key["n"]), "exponent": _b64int(key["e"])}


def load_private(path):
    with open(path, encoding="utf-8") as f:
        k = json.load(f)
    return {x: int(k[x], 16) for x in ("n", "e", "d")}


def load_public(path):
    with open(path, encoding="utf-8") as f:
        k = json.load(f)
    return (int.from_bytes(base64.b64decode(k["modulus"]), "big"),
            int.from_bytes(base64.b64decode(k["exponent"]), "big"))


def _encode(data, k):
    t = DIGEST_INFO_SHA256 + hashlib.sha256(data).digest()
    return b"\x00\x01" + b"\xff" * (k - len(t) - 3) + b"\x00" + t


def sign(data, key):
    k = (key["n"].bit_length() + 7) // 8
    m = int.from_bytes(_encode(data, k), "big")
    return pow(m, key["d"], key["n"]).to_bytes(k, "big")


def verify(data, sig, n, e):
    k = (n.bit_length() + 7) // 8
    if len(sig) != k:
        return False
    s = int.from_bytes(sig, "big")
    if s >= n:
        return False
    return secrets.compare_digest(pow(s, e, n).to_bytes(k, "big"), _encode(data, k))


def main():
    if len(sys.argv) >= 3 and sys.argv[1] == "keygen":
        folder = sys.argv[2]
        os.makedirs(folder, exist_ok=True)
        priv = os.path.join(folder, "release-key-PRIVATE.json")
        if os.path.exists(priv):
            sys.exit("A private key already exists there; refusing to overwrite it: " + priv)
        print("Generating RSA-3072 key (takes a few seconds)...")
        key = keygen()
        with open(priv, "w", encoding="utf-8") as f:
            json.dump({x: format(key[x], "x") for x in ("n", "e", "d", "p", "q")}, f, indent=1)
        pub = os.path.join(folder, "public-key.json")
        with open(pub, "w", encoding="utf-8") as f:
            json.dump(public_dict(key), f, indent=1)
        print("Private key (keep secret, back it up, never upload):", priv)
        print("Public key:", pub)
    elif len(sys.argv) == 5 and sys.argv[1] == "verify":
        n, e = load_public(sys.argv[2])
        data = open(sys.argv[3], "rb").read()
        sig = base64.b64decode(open(sys.argv[4], "rb").read())
        ok = verify(data, sig, n, e)
        print("VALID" if ok else "INVALID")
        sys.exit(0 if ok else 1)
    else:
        print(__doc__)
        sys.exit(2)


if __name__ == "__main__":
    main()
