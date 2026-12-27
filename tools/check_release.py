#!/usr/bin/env python3
"""Used by the build: the tag, version.json, its signature and the source files must all agree."""
import base64
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import release  # noqa: E402
import rsa_tool  # noqa: E402

data = open(os.path.join(release.OUT, "version.json"), "rb").read()
sig = base64.b64decode(open(os.path.join(release.OUT, "version.json.sig"), "rb").read())
man = json.loads(data.decode("utf-8"))
if man["version"] != sys.argv[1]:
    sys.exit("Tag %s does not match release/version.json %s" % (sys.argv[1], man["version"]))
for kind, src in (("windows", release.WIN), ("maclinux", release.PY)):
    if not rsa_tool.verify(data, sig, *release.embedded_public_key(src)):
        sys.exit("version.json is not signed with the key inside " + src)
    for path in (src, os.path.join(release.OUT, man["files"][kind]["file"])):
        if release.sha256(path) != man["files"][kind]["sha256"]:
            sys.exit("SHA-256 mismatch: " + path)
if release.sha256(os.path.join(release.OUT, "Claude-Accounts.zip")) != man["files"]["zip"]["sha256"]:
    sys.exit("SHA-256 mismatch: Claude-Accounts.zip")
print("Release %s: signature and files OK" % man["version"])
