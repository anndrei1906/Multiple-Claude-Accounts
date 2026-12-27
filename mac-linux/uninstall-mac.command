#!/bin/bash
# Claude Accounts - uninstaller for macOS
rm -rf "$HOME/Applications/Claude Accounts.app"
echo "Claude Accounts was removed."
read -r -p "Also delete the extra Claude profiles and their sign-ins? [y/N] " a
if [[ "$a" =~ ^[YyDd] ]]; then
  rm -rf "$HOME/Library/Application Support"/Claude-Cont[0-9]* "$HOME/Library/Application Support/Claude-Accounts.json"
  echo "Profiles deleted."
fi
