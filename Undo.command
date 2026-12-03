#!/bin/bash
set -euo pipefail
if pgrep -x LinearMouse >/dev/null; then
 osascript -e 'tell application "LinearMouse" to quit'
 for n in {1..20}; do
   if ! pgrep -x LinearMouse >/dev/null; then break; fi
   sleep 0.2
 done
 if pgrep -x LinearMouse >/dev/null; then echo "Quit LinearMouse and try again."; exit 1; fi
fi
for configdir in "$HOME/Library/Application Support/linearmouse" "$HOME/.config/linearmouse"; do
 config="$configdir/linearmouse.json"
 if [[ -f "$config.normalizer-original" ]]; then
   cp -p "$config.normalizer-original" "$config"
   rm "$config.normalizer-original"
 elif [[ -f "$config.normalizer-was-absent" ]]; then
   rm -f "$config" "$config.normalizer-was-absent"
 fi
done
echo "Original configuration restored. LinearMouse is quit. Turn off its Launch at login setting if desired."
echo "Press Return to close."
read -r _
