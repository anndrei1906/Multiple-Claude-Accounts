#!/usr/bin/env bash
# Claude Accounts - installer for Linux (Ubuntu / Debian and others). No root needed except to add python3-tk.
set -e
cd "$(dirname "$0")"
if ! command -v python3 >/dev/null 2>&1 || ! python3 -c 'import tkinter' >/dev/null 2>&1; then
  echo "Python 3 with Tk (python3-tk) is required."
  if command -v apt-get >/dev/null 2>&1; then
    read -r -p "Install it now with 'sudo apt-get install -y python3-tk'? [Y/n] " a
    if [[ -z "$a" || "$a" =~ ^[YyDd] ]]; then sudo apt-get install -y python3-tk; else exit 1; fi
  else
    echo "Install the Tk package for Python 3 with your package manager (e.g. dnf install python3-tkinter), then run again."
    exit 1
  fi
fi
if ! command -v claude-desktop >/dev/null 2>&1 && ! command -v claude-desktop-unofficial >/dev/null 2>&1; then
  echo "Note: Claude Desktop (claude-desktop) was not found. Install it first: https://code.claude.com/docs/en/desktop-linux"
fi
DEST="$HOME/.local/share/claude-accounts"
APPS="$HOME/.local/share/applications"
mkdir -p "$DEST" "$APPS"
cp claude_accounts.py "$DEST/claude_accounts.py"
chmod +x "$DEST/claude_accounts.py"
ICON="$(ls /usr/share/icons/hicolor/*/apps/claude*.png 2>/dev/null | sort -t/ -k6 -V | tail -1)"
[ -z "$ICON" ] && ICON="claude-desktop"
cat > "$APPS/claude-accounts.desktop" <<DESK
[Desktop Entry]
Type=Application
Name=Claude Accounts
Name[ro]=Conturi Claude
Comment=Switch between several Claude Desktop accounts
Comment[ro]=Comută între mai multe conturi Claude Desktop
Exec=python3 "$DEST/claude_accounts.py"
Icon=$ICON
Terminal=false
Categories=Utility;Network;
StartupWMClass=Claude-accounts
DESK
update-desktop-database "$APPS" >/dev/null 2>&1 || true
echo "Installed. Find 'Claude Accounts' in your applications menu and pin it to the dock/taskbar."
nohup python3 "$DEST/claude_accounts.py" >/dev/null 2>&1 &
