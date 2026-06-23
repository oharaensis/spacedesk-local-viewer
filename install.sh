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

URL="http://localhost:$PORT/index.html"
BROWSER="$(command -v opera || command -v google-chrome || command -v chromium || command -v firefox || true)"
ICON="$SCRIPT_DIR/site/img/Logo.png"

# Build the launch command. For Chromium-family browsers (opera/chrome/chromium)
# use a DEDICATED profile so the sub-display window is isolated from normal
# browsing and reliably opens fullscreen (no stray tabs, no public-viewer mixups).
case "$BROWSER" in
  *opera*|*chrome*|*chromium*)
    BROWSER_CMD="$BROWSER --user-data-dir=\"\$HOME/.config/spacedesk-kiosk-profile\" --no-first-run --no-default-browser-check --start-fullscreen \"$URL\"";;
  *)
    BROWSER_CMD="$BROWSER --new-window \"$URL\"";;
esac
# serve + keep screen awake + open the viewer (inner command; wrapped in sh -c below)
INNER="D=\"$SCRIPT_DIR\"; \"\$D/serve.sh\" $PORT >/dev/null 2>&1 & sleep 1; setsid \"\$D/keepawake.sh\" >/dev/null 2>&1 & exec $BROWSER_CMD"

AUTOSTART_DIR="$HOME/.config/autostart"
mkdir -p "$AUTOSTART_DIR"

# 1) the local web server (always autostarts at login)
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

# 2) clickable launcher (app menu + Desktop): opens the viewer fullscreen,
#    auto-connects, keeps the screen awake, isolated profile.
APP_DIR="$HOME/.local/share/applications"; mkdir -p "$APP_DIR"
make_launcher() {
  cat > "$1" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=spacedesk Sub-display
Comment=Open the local spacedesk viewer fullscreen (auto-connect, no screen lock)
Exec=sh -c '$INNER'
Icon=$ICON
Terminal=false
Categories=Utility;
EOF
}
make_launcher "$APP_DIR/spacedesk-viewer.desktop"
update-desktop-database "$APP_DIR" 2>/dev/null || true
echo "installed: $APP_DIR/spacedesk-viewer.desktop"
DESKTOP_DIR="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
if [ -d "$DESKTOP_DIR" ]; then
  make_launcher "$DESKTOP_DIR/spacedesk-subdisplay.desktop"
  chmod +x "$DESKTOP_DIR/spacedesk-subdisplay.desktop"
  gio set "$DESKTOP_DIR/spacedesk-subdisplay.desktop" metadata::trusted true 2>/dev/null || true
  echo "installed: $DESKTOP_DIR/spacedesk-subdisplay.desktop (desktop icon)"
fi

# 3) optional: launch it automatically at login (full appliance)
if [ "$KIOSK" = "1" ]; then
  cat > "$AUTOSTART_DIR/spacedesk-viewer-kiosk.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=spacedesk viewer (kiosk)
Comment=Open the spacedesk viewer fullscreen at login
Exec=sh -c 'sleep 6; $INNER'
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
