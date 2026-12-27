#!/bin/bash
# VAL Accounts - installer for macOS. Creates "VAL Accounts.app" in ~/Applications.
set -e
cd "$(dirname "$0")"
PY="$(command -v python3 || true)"
if [ -z "$PY" ] || ! "$PY" -c 'import tkinter' >/dev/null 2>&1; then
  echo "Python 3 with Tk is required."
  echo "  - Run:  xcode-select --install   (installs Apple's Python 3)"
  echo "  - or with Homebrew:  brew install python python-tk"
  echo "Then run this installer again."
  read -n 1 -s -r -p "Press any key to close..."
  exit 1
fi
APP="$HOME/Applications/VAL Accounts.app"
rm -rf "$HOME/Applications/Claude Accounts.app"   # name used up to 1.4.0
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp claude_accounts.py "$APP/Contents/Resources/claude_accounts.py"
cat > "$APP/Contents/MacOS/claude-accounts" <<LAUNCH
#!/bin/bash
exec "$PY" "\$(dirname "\$0")/../Resources/claude_accounts.py"
LAUNCH
chmod +x "$APP/Contents/MacOS/claude-accounts"
[ -f app.icns ] && cp app.icns "$APP/Contents/Resources/AppIcon.icns"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>VAL Accounts</string>
  <key>CFBundleDisplayName</key><string>VAL Accounts</string>
  <key>CFBundleIdentifier</key><string>io.github.claude-accounts</string>
  <key>CFBundleVersion</key><string>1.0</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleExecutable</key><string>claude-accounts</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>LSMinimumSystemVersion</key><string>10.15</string>
</dict></plist>
PLIST
xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true
touch "$APP"
echo "Installed: $APP"
echo "Tip: drag it to the Dock to keep it there."
open "$APP"
