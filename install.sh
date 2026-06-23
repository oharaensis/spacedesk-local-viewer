#!/bin/bash
# Set up the local spacedesk viewer on THIS machine:
#   - fetch viewer assets if missing
#   - install a desktop autostart entry so the local server runs at login
#   - (optional) --kiosk: also auto-launch a browser fullscreen to the viewer
#
# Usage:
#   ./install.sh                      # server autostart only
#   ./install.sh --ip 192.168.1.57    # also auto-connect to that PC
#   ./install.sh --ip 192.168.1.57 --kiosk   # full appliance: boot -> sub-display
#
# Works on any Linux desktop that uses XDG autostart (XFCE, Cinnamon, GNOME, KDE...).
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT=8899
IP=""
KIOSK=0
while [ $# -gt 0 ]; do
  case "$1" in
    --ip) IP="$2"; shift 2;;
    --kiosk) KIOSK=1; shift;;
    --port) PORT="$2"; shift 2;;
    *) echo "unknown arg: $1"; exit 1;;
  esac
done

chmod +x "$SCRIPT_DIR"/*.sh
"$SCRIPT_DIR/fetch-viewer.sh" "$IP"

AUTOSTART_DIR="$HOME/.config/autostart"
mkdir -p "$AUTOSTART_DIR"

# 1) the local web server
cat > "$AUTOSTART_DIR/spacedesk-viewer-server.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=spacedesk viewer server
Comment=Serves the local spacedesk HTML5 viewer (PNA workaround)
Exec=$SCRIPT_DIR/serve.sh $PORT
Terminal=false
X-GNOME-Autostart-enabled=true
EOF
echo "installed: $AUTOSTART_DIR/spacedesk-viewer-server.desktop"

# 2) optional kiosk browser
if [ "$KIOSK" = "1" ]; then
  BROWSER="$(command -v opera || command -v google-chrome || command -v chromium || command -v firefox)"
  cat > "$AUTOSTART_DIR/spacedesk-viewer-kiosk.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=spacedesk viewer (kiosk)
Comment=Open the spacedesk viewer fullscreen at login
Exec=sh -c 'sleep 6; setsid "$SCRIPT_DIR/keepawake.sh" >/dev/null 2>&1 & exec $BROWSER --new-window --start-fullscreen "http://localhost:$PORT/index.html"'
Terminal=false
X-GNOME-Autostart-enabled=true
EOF
  echo "installed: $AUTOSTART_DIR/spacedesk-viewer-kiosk.desktop (browser: $BROWSER)"
fi

echo
echo "Setup complete."
echo "  Local viewer URL : http://localhost:$PORT/index.html"
[ -n "$IP" ] && echo "  Auto-connects to : $IP"
echo "  Next login/boot  : server starts automatically."
echo "  Start now without reboot:  $SCRIPT_DIR/serve.sh $PORT &"
