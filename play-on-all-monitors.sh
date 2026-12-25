#!/bin/bash
# Opens the screensaver full screen on every connected monitor, a different scene on each.
#   ./play-on-all-monitors.sh          start      (Alt+F4 closes a window)
#   ./play-on-all-monitors.sh stop     close all of them
#   ./play-on-all-monitors.sh dry      only print what it would run
# Uses Firefox if it is installed, otherwise Chrome or Chromium.   FPS=30 ./play-on-all-monitors.sh  runs cooler and quieter.
here="$(cd "$(dirname "$0")" && pwd)"; page="file://$here/offline/christmas.html"; [ -f "$here/offline/christmas.html" ] || page="https://tstandley.github.io/christmas/christmas.html"
ff="$(command -v firefox)"; prof="${XDG_CACHE_HOME:-$HOME/.cache}/christmas-screensaver"
# the snap version of Firefox may only write inside its own folder
[ -n "$ff" ] && [ -d "$HOME/snap/firefox/common" ] && prof="$HOME/snap/firefox/common/christmas-screensaver"
if [ "$1" = stop ]; then pkill -f -- "(--profile |user-data-dir=)$prof/"; exit 0; fi
chrome="$(command -v google-chrome || command -v google-chrome-stable || command -v chromium || command -v chromium-browser)"
[ -z "$ff$chrome" ] && { echo "Firefox, Google Chrome or Chromium is needed."; exit 1; }
i=0
while read -r w h x y; do
  url="$page?offset=$i${FPS:+&fps=$FPS}"
  if [ -n "$ff" ]; then cmd=("$ff" --no-remote --profile "$prof/$i" --kiosk --kiosk-monitor "$i" "$url")
  else cmd=("$chrome" --user-data-dir="$prof/$i" --no-first-run --no-default-browser-check --ozone-platform=x11 --window-position="$x,$y" --window-size="$w,$h" --kiosk "$url"); fi
  if [ "$1" = dry ]; then printf '%q ' "${cmd[@]}"; echo; else
    mkdir -p "$prof/$i"
    [ -n "$ff" ] && printf 'user_pref("%s", %s);\n' browser.aboutwelcome.enabled false browser.shell.checkDefaultBrowser false datareporting.policy.dataSubmissionPolicyBypassNotification true browser.startup.homepage_override.mstone '"ignore"' full-screen-api.warning.timeout 0 browser.sessionstore.resume_from_crash false > "$prof/$i/user.js"
    "${cmd[@]}" >/dev/null 2>&1 & sleep 1.2; fi
  i=$((i+1))
done < <(xrandr --query | grep ' connected' | grep -oE '[0-9]+x[0-9]+\+[0-9]+\+[0-9]+' | tr 'x+' '  ' | sort -n -k3)
