#!/usr/bin/env python3
"""
Claude Accounts - make a signed release.

    python tools/release.py --key "<path>/release-key-PRIVATE.json" --version 1.2.0 \
        --notes-ro "Ce e nou" --notes-en "What's new"

Run it from the repository folder. It:
  1. writes the version number into windows/switcher.ps1 and mac-linux/claude_accounts.py,
  2. copies both into release/, computes their SHA-256,
  3. writes release/version.json and signs it (release/version.json.sig),
  4. checks the signature with the public key built into the apps,
  5. builds release/Claude-Accounts.zip for new users (its hash is in version.json too).
Then commit and push the repository (or upload the changed files on github.com).
Installed apps pick the update up the next time their panel opens.
"""
import argparse
import base64
import datetime
import hashlib
import json
import os
import re
import sys
import zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rsa_tool  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WIN = os.path.join(ROOT, "windows", "switcher.ps1")
PY = os.path.join(ROOT, "mac-linux", "claude_accounts.py")
OUT = os.path.join(ROOT, "release")
ZIP_FILES = ["README.md", "LICENSE", "windows/Install.cmd", "windows/Uninstall.cmd", "windows/switcher.ps1",
             "mac-linux/claude_accounts.py", "mac-linux/app.png", "mac-linux/app.icns", "mac-linux/install-mac.command", "mac-linux/uninstall-mac.command",
             "mac-linux/install-linux.sh", "mac-linux/uninstall-linux.sh"]


def vtuple(v):
    return tuple(int(x) for x in v.split("."))


def set_version(path, pattern, repl):
    raw = open(path, "rb").read()
    text = raw.decode("utf-8-sig")
    new, n = re.subn(pattern, repl, text, count=1, flags=re.M)
    if n != 1:
        sys.exit("Version line not found in " + path)
    bom = raw.startswith(b"\xef\xbb\xbf")
    data = new.encode("utf-8")
    open(path, "wb").write((b"\xef\xbb\xbf" if bom else b"") + data)


def embedded_public_key(path):
    text = open(path, encoding="utf-8-sig").read()
    m = re.search(r"UPDATE_PUBKEY_N\s*=\s*['\"]([A-Za-z0-9+/=]+)['\"]", text)
    e = re.search(r"UPDATE_PUBKEY_E\s*=\s*['\"]([A-Za-z0-9+/=]+)['\"]", text)
    if not (m and e):
        sys.exit("Public key not found in " + path)
    return (int.from_bytes(base64.b64decode(m.group(1)), "big"), int.from_bytes(base64.b64decode(e.group(1)), "big"))


def sha256(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--key", required=True, help="path to release-key-PRIVATE.json")
    ap.add_argument("--version", required=True, help="e.g. 1.2.0")
    ap.add_argument("--notes-ro", default="")
    ap.add_argument("--notes-en", default="")
    a = ap.parse_args()
    if not re.fullmatch(r"\d+\.\d+\.\d+", a.version):
        sys.exit("Version must look like 1.2.0")

    old = os.path.join(OUT, "version.json")
    if os.path.exists(old):
        prev = json.load(open(old, encoding="utf-8"))["version"]
        if vtuple(a.version) <= vtuple(prev):
            sys.exit("New version %s must be higher than the published %s" % (a.version, prev))

    set_version(WIN, r"^\$AppVersion\s*=\s*'[^']*'", "$AppVersion = '%s'" % a.version)
    set_version(PY, r'^APP_VERSION\s*=\s*"[^"]*"', 'APP_VERSION = "%s"' % a.version)

    os.makedirs(OUT, exist_ok=True)
    files = {}
    for kind, src, name in (("windows", WIN, "switcher.ps1"), ("maclinux", PY, "claude_accounts.py")):
        dst = os.path.join(OUT, name)
        open(dst, "wb").write(open(src, "rb").read())
        files[kind] = {"file": name, "sha256": sha256(dst), "size": os.path.getsize(dst)}

    zpath = os.path.join(OUT, "Claude-Accounts.zip")
    with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED) as z:
        for rel in ZIP_FILES:
            info = zipfile.ZipInfo("Claude-Accounts/" + rel, date_time=datetime.datetime.now().timetuple()[:6])
            info.external_attr = (0o755 if rel.endswith((".sh", ".command", ".py")) else 0o644) << 16
            info.compress_type = zipfile.ZIP_DEFLATED
            z.writestr(info, open(os.path.join(ROOT, rel), "rb").read())
    files["zip"] = {"file": "Claude-Accounts.zip", "sha256": sha256(zpath), "size": os.path.getsize(zpath)}

    manifest = {
        "app": "claude-accounts",
        "version": a.version,
        "date": datetime.date.today().isoformat(),
        "notes": {"ro": a.notes_ro, "en": a.notes_en or a.notes_ro},
        "files": files,
    }
    data = (json.dumps(manifest, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
    key = rsa_tool.load_private(a.key)
    sig = rsa_tool.sign(data, key)
    open(os.path.join(OUT, "version.json"), "wb").write(data)
    open(os.path.join(OUT, "version.json.sig"), "wb").write(base64.b64encode(sig) + b"\n")

    for src in (WIN, PY):
        n, e = embedded_public_key(src)
        if not rsa_tool.verify(data, sig, n, e):
            sys.exit("Signature does NOT match the public key inside %s. Wrong private key?" % src)

    print("Release %s ready in %s" % (a.version, OUT))
    print("  version.json, version.json.sig, switcher.ps1, claude_accounts.py, Claude-Accounts.zip")
    print("Signature checked against the public key in both apps: OK")
    print("Now commit and push the repository so installed apps can find it.")


if __name__ == "__main__":
    main()
