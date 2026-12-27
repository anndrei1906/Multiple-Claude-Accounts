#!/bin/bash
# VAL Accounts - uninstaller for macOS
PL="$HOME/Library/LaunchAgents/io.github.claude-accounts.updates.plist"
launchctl unload "$PL" 2>/dev/null
rm -f "$PL" "$HOME/Library/Application Support/Claude-Accounts-updates.json"
rm -rf "$HOME/Applications/VAL Accounts.app" "$HOME/Applications/Claude Accounts.app"
echo "VAL Accounts was removed."
read -r -p "Also delete the extra Claude profiles and their sign-ins? [y/N] " a
if [[ "$a" =~ ^[YyDd] ]]; then
  rm -rf "$HOME"/.claude-cont[0-9]* "$HOME/Library/Application Support"/Claude-Cont[0-9]* "$HOME/Library/Application Support/Claude-Accounts.json"
  echo "Profiles deleted."
fi
