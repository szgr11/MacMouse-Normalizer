#!/bin/bash
set -euo pipefail
trap 'echo "Setup stopped. Review the error above; press Return to close."; read -r _' ERR
cd "$(dirname "$0")"
[[ "$(uname -s)" == Darwin ]] || { echo "Run this on your Mac."; exit 1; }
app="/Applications/LinearMouse.app"
if [[ ! -d "$app" ]]; then app="$HOME/Applications/LinearMouse.app"; fi
if [[ ! -d "$app" ]]; then
  work=$(mktemp -d)
  trap 'hdiutil detach "$work/mount" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
  echo "Downloading LinearMouse from its official GitHub release..."
  curl --fail --location --proto '=https' --tlsv1.2 --retry 2 'https://github.com/linearmouse/linearmouse/releases/latest/download/LinearMouse.dmg' -o "$work/LinearMouse.dmg"
  hdiutil attach "$work/LinearMouse.dmg" -nobrowse -readonly -mountpoint "$work/mount"
  spctl --assess --type execute "$work/mount/LinearMouse.app"
  mkdir -p "$HOME/Applications"
  ditto "$work/mount/LinearMouse.app" "$app"
fi
# Quit before changing configuration. No system mouse/trackpad preferences are written.
if pgrep -x LinearMouse >/dev/null; then
  osascript -e 'tell application "LinearMouse" to quit'
  for n in {1..20}; do
    if ! pgrep -x LinearMouse >/dev/null; then break; fi
    sleep 0.2
  done
  if pgrep -x LinearMouse >/dev/null; then echo "Quit LinearMouse, then run again."; exit 1; fi
fi
configdir="$HOME/Library/Application Support/linearmouse"
if [[ ! -f "$configdir/linearmouse.json" && -f "$HOME/.config/linearmouse/linearmouse.json" ]]; then
 configdir="$HOME/.config/linearmouse"
fi
mkdir -p "$configdir"
config="$configdir/linearmouse.json"
if [[ ! -f "$config.normalizer-original" && ! -f "$config.normalizer-was-absent" ]]; then
 if [[ -f "$config" ]]; then cp -p "$config" "$config.normalizer-original"; else touch "$config.normalizer-was-absent"; fi
fi
# Match current macOS direction without changing the trackpad setting.
natural=$(defaults read -g com.apple.swipescrolldirection 2>/dev/null || echo 1)
if [[ "$natural" == 0 ]]; then
  sed 's/"vertical": true/"vertical": false/' mouse-only.json > "$config"
else
  cp mouse-only.json "$config"
fi
open "$app"
echo "Mouse-only preset applied. Grant LinearMouse Accessibility permission when prompted."
echo "In LinearMouse, enable Launch at login if desired."
echo "Your trackpad has no matching rule and keeps its system behavior."
echo "Quit other mouse-scrolling utilities to avoid double reversal."
echo "Press Return to close."
read -r _
