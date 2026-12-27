#!/usr/bin/env bash
# Claude Accounts - uninstaller for Linux
C="${XDG_CONFIG_HOME:-$HOME/.config}"
systemctl --user disable --now claude-accounts-update.timer >/dev/null 2>&1 || true
rm -f "$C"/systemd/user/claude-accounts-update.{service,timer} "$C/autostart/claude-accounts-update.desktop" "$C/Claude-Accounts-updates.json"
rm -rf "$HOME/.local/share/claude-accounts" "$HOME/.local/share/applications/claude-accounts.desktop"
update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true
echo "Claude Accounts was removed."
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
read -r -p "Also delete the extra Claude profiles and their sign-ins? [y/N] " a
if [[ "$a" =~ ^[YyDd] ]]; then
  rm -rf "$HOME"/.claude-cont[0-9]* "$CFG"/Claude-Cont[0-9]* "$CFG/Claude-Accounts.json"
  echo "Profiles deleted."
fi
