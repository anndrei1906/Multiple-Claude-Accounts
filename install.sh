#!/usr/bin/env bash
# Claude Accounts by Virtuos Art Lab - one installer for macOS and Linux. It detects the system by itself.
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/anndrei1906/Multiple-Claude-Accounts/main/install.sh)"
set -euo pipefail
REPO="https://raw.githubusercontent.com/anndrei1906/Multiple-Claude-Accounts/main/release"
REPO="${CLAUDE_ACCOUNTS_URL:-$REPO}"
SETUP="https://github.com/anndrei1906/Multiple-Claude-Accounts/releases/latest/download/Claude-Accounts-Setup.exe"

case "$(uname -s)" in
  Darwin) OS="macOS"; RUN="install-mac.command" ;;
  Linux)
    if grep -qi microsoft /proc/version 2>/dev/null; then
      echo "This is Linux inside Windows (WSL). Install the Windows version instead: $SETUP"; exit 1
    fi
    OS="Linux"; RUN="install-linux.sh" ;;
  MINGW*|MSYS*|CYGWIN*) echo "This is Windows. Download and run: $SETUP"; exit 1 ;;
  *) echo "Unsupported system: $(uname -s)"; exit 1 ;;
esac
echo "Detected system: $OS"

if ! command -v python3 >/dev/null 2>&1; then
  if [ "$OS" = macOS ]; then echo "Python 3 is needed. Run: xcode-select --install - then try again."
  else echo "Python 3 is needed. Ubuntu/Debian: sudo apt install python3 python3-tk - then try again."; fi
  exit 1
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
curl -fsSL "$REPO/version.json" -o "$TMP/version.json"
curl -fsSL "$REPO/Claude-Accounts.zip" -o "$TMP/app.zip"
python3 - "$TMP" <<'PY'
import hashlib, json, sys, zipfile
t = sys.argv[1]
man = json.load(open(t + "/version.json", encoding="utf-8"))
if hashlib.sha256(open(t + "/app.zip", "rb").read()).hexdigest() != man["files"]["zip"]["sha256"]:
    sys.exit("The download is damaged or was changed (SHA-256 mismatch). Nothing was installed.")
zipfile.ZipFile(t + "/app.zip").extractall(t)
print("Installing Claude Accounts " + man["version"])
PY
bash "$TMP/Claude-Accounts/mac-linux/$RUN"
