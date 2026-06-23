#!/bin/bash
# Serve the local spacedesk HTML5 viewer.
#
# Why this exists: modern browsers (Chrome/Opera/Edge/Firefox) block a WebSocket
# from a PUBLIC site (viewer.spacedesk.net) to a PRIVATE LAN IP (your Windows PC)
# under the "Private Network Access" / "Local Network Access" security policy.
# By serving the SAME viewer files from this machine (localhost), the connection
# becomes localhost -> LAN, which the policy allows. The spacedesk server is
# untouched.
#
# Usage: ./serve.sh [PORT]   (default port 8899)
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT="${1:-8899}"
SITE="$SCRIPT_DIR/site"

if [ ! -f "$SITE/index.html" ]; then
  echo "viewer files missing; fetching..." >&2
  "$SCRIPT_DIR/fetch-viewer.sh"
fi

# already serving? don't start a duplicate
if curl -s -o /dev/null --max-time 2 "http://localhost:$PORT/index.html"; then
  echo "spacedesk viewer already served on http://localhost:$PORT/" >&2
  exit 0
fi

cd "$SITE"
echo "Serving spacedesk viewer at http://localhost:$PORT/  (Ctrl+C to stop)" >&2
exec python3 -m http.server "$PORT" --bind 0.0.0.0
