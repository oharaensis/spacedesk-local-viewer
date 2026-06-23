#!/bin/bash
# Download the spacedesk HTML5 viewer assets from viewer.spacedesk.net into ./site
# (so we don't redistribute spacedesk's files in this repo).
#
# Optional: pass a server IP to bake in auto-connect on page load.
#   ./fetch-viewer.sh [SPACEDESK_SERVER_IP]
# e.g. ./fetch-viewer.sh 192.168.1.57   -> viewer auto-connects to that PC.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SITE="$SCRIPT_DIR/site"
BASE="http://viewer.spacedesk.net"          # MUST be http:// (its https cert is wrong)
IP="${1:-}"

mkdir -p "$SITE/img"
echo "Downloading viewer from $BASE ..."
# root page is served at "/" -> save as index.html
curl -fsSL "$BASE/" -o "$SITE/index.html"
for f in spacedesk.min.js styles.css app.manifest; do
  curl -fsSL "$BASE/$f" -o "$SITE/$f" || echo "  (optional $f not found)"
done
for f in Logo.png favicon.ico icon_ios.png logo-icon.png logo-icon@2x.png \
         logo-icon-animation.gif logo-icon-animation@2x.gif help-tray.jpg help-about.jpg; do
  curl -fsSL "$BASE/img/$f" -o "$SITE/img/$f" 2>/dev/null || true
done
find "$SITE/img" -type f -size 0 -delete 2>/dev/null || true

# strip any previously injected auto-connect block, then optionally re-add
sed -i '/<!-- spacedesk-autoconnect -->/,/<!-- \/spacedesk-autoconnect -->/d' "$SITE/index.html"
if [ -n "$IP" ]; then
  echo "Baking in auto-connect to $IP ..."
  AC="<!-- spacedesk-autoconnect --><script>window.addEventListener('load',function(){setTimeout(function(){var s=document.getElementById('server');if(s)s.value='${IP}';var b=document.getElementById('buttonLogin');if(b)b.click();},1500);});</script><!-- /spacedesk-autoconnect -->"
  # insert just before </body>
  sed -i "s#</body>#${AC}</body>#" "$SITE/index.html"
fi
echo "Done -> $SITE"
