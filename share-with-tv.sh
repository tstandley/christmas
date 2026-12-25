#!/bin/bash
# Serves ONLY the screensaver to devices on your home network, until you press Ctrl+C.
here="$(cd "$(dirname "$0")" && pwd)"; port="${1:-8025}"; tmp="$(mktemp -d)"; srv=; trap '[ -n "$srv" ] && kill "$srv" 2>/dev/null; rm -rf "$tmp"' EXIT; trap 'exit 0' INT TERM HUP
cp "$here/christmas.html" "$tmp/pc.html"; cp "$here/christmas-tv.html" "$tmp/tv.html"; for d in a4k atv stills; do cp -r "$here/$d" "$tmp/$d"; done
printf '<!DOCTYPE html><meta charset="utf-8"><title>Christmas</title><meta http-equiv="refresh" content="0;url=tv.html">' > "$tmp/index.html"
ip="$(ip route get 1.1.1.1 2>/dev/null | grep -oE 'src [0-9.]+' | cut -d' ' -f2)"; ip="${ip:-$(hostname -I | cut -d' ' -f1)}"
echo; echo "  On the TV's web browser, open:      http://$ip:$port"; echo "  On other computers, open:           http://$ip:$port/pc.html"; echo; echo "  Keep this window open. Press Ctrl+C to stop sharing."; echo
cd "$tmp" && { python3 -m http.server "$port" >/dev/null & srv=$!; wait "$srv"; }
