#!/bin/bash
# Opens the screensaver full screen on every connected monitor, a different scene on each.
#   ./play-on-all-monitors.sh          start      (Alt+F4 closes a window)
#   ./play-on-all-monitors.sh stop     close all of them
#   ./play-on-all-monitors.sh dry      only print what it would run
here="$(cd "$(dirname "$0")" && pwd)"; prof="${XDG_CACHE_HOME:-$HOME/.cache}/christmas-screensaver"
if [ "$1" = stop ]; then pkill -f "user-data-dir=$prof/" ; exit 0; fi
chrome="$(command -v google-chrome || command -v google-chrome-stable || command -v chromium || command -v chromium-browser)"
[ -z "$chrome" ] && { echo "Google Chrome or Chromium is needed."; exit 1; }
i=0
while read -r w h x y; do
  cmd=("$chrome" --user-data-dir="$prof/$i" --no-first-run --no-default-browser-check --ozone-platform=x11 --window-position="$x,$y" --window-size="$w,$h" --kiosk "file://$here/christmas.html?offset=$i")
  if [ "$1" = dry ]; then printf '%q ' "${cmd[@]}"; echo; else mkdir -p "$prof/$i"; "${cmd[@]}" >/dev/null 2>&1 & sleep 1.2; fi
  i=$((i+1))
done < <(xrandr --query | grep ' connected' | grep -oE '[0-9]+x[0-9]+\+[0-9]+\+[0-9]+' | tr 'x+' '  ' | sort -n -k3)
