#!/bin/bash
# Serves ONLY the two screensaver pages to devices on your home network, until you press Ctrl+C.
here="$(cd "$(dirname "$0")" && pwd)"; port="${1:-8025}"; tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
ln "$here/christmas.html" "$tmp/pc.html" 2>/dev/null || cp "$here/christmas.html" "$tmp/pc.html"
ln "$here/christmas-tv.html" "$tmp/tv.html" 2>/dev/null || cp "$here/christmas-tv.html" "$tmp/tv.html"
printf '<!DOCTYPE html><meta charset="utf-8"><title>Christmas</title><meta http-equiv="refresh" content="0;url=tv.html">' > "$tmp/index.html"
ip="$(ip route get 1.1.1.1 2>/dev/null | grep -oE 'src [0-9.]+' | cut -d' ' -f2)"; ip="${ip:-$(hostname -I | cut -d' ' -f1)}"
echo; echo "  On the TV's web browser, open:      http://$ip:$port"; echo "  On other computers, open:           http://$ip:$port/pc.html"; echo; echo "  Keep this window open. Press Ctrl+C to stop sharing."; echo
cd "$tmp" && python3 -m http.server "$port" >/dev/null
