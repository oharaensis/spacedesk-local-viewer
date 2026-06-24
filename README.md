# spacedesk-local-viewer

Use a Linux machine as a **spacedesk** secondary display through the browser
(HTML5 Viewer), even on modern browsers that block the official online viewer.

## The problem this solves

The official viewer at `http://viewer.spacedesk.net` is a **public** website. When
you enter your Windows PC's LAN IP (e.g. `192.168.1.57`) it tries to open a
WebSocket `ws://192.168.1.57:28252`. Modern browsers (Chrome, Opera, Edge, and
recent Firefox) **block a public site from connecting to a private/LAN address**
under the *Private Network Access / Local Network Access* security policy. The
result is the red **"Connection Timeout"** screen — even though the spacedesk
server, the port, the firewall, and the network are all fine.

(You can confirm the server is fine from the Linux box itself:
`curl -i -N -H "Connection: Upgrade" -H "Upgrade: websocket" -H "Sec-WebSocket-Version: 13" -H "Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==" http://<WIN_IP>:28252/`
returns `101 Switching Protocols`.)

## The fix

Serve the **exact same viewer files from this machine** (localhost). The
connection becomes `localhost -> LAN`, which the policy allows. **Nothing on the
Windows side changes.**

## Quick start

```bash
git clone <your-repo-url> spacedesk-viewer
cd spacedesk-viewer
./install.sh --ip 192.168.1.57            # use YOUR Windows PC's IP
# open the browser to:  http://localhost:8899/index.html
```

`install.sh` also creates a **clickable launcher** (app menu + a Desktop icon
"spacedesk Sub-display"). It opens the viewer **fullscreen in a dedicated browser
profile** — isolated from your normal browsing, so you never accidentally end up
on the public `viewer.spacedesk.net` (which goes red due to the policy above).

- `./install.sh` — fetch viewer + create the desktop/menu launcher. Nothing runs
  at login; the launcher starts the local server on demand when you open it.
- `./install.sh --ip 192.168.1.57` — also auto-connect to that PC on page load.
- `./install.sh --ip 192.168.1.57 --kiosk` — full appliance: boot → server →
  browser fullscreen → auto-connect. Just power on the machine.

Run the server manually without rebooting:

```bash
./serve.sh           # serves http://localhost:8899/
```

## Using it on another Linux machine

Yes — it's fully portable. The scripts use `$HOME` / their own directory, not
hard-coded paths, and the launcher uses XDG desktop entries (works on XFCE,
Cinnamon, GNOME, KDE). Just `git clone` and run `./install.sh` there too. Set
`--ip` to that location's Windows PC.

Requirements: `python3`, `curl`, and a browser. The Windows PC must be running
the **spacedesk DRIVER (server)**, set to **ON**, on the **same LAN**.

## No screen lock while in use

`keepawake.sh` disables the X screensaver (which is what triggers `light-locker`
on Mint/XFCE) for as long as a viewer browser is open, and restores it when the
browser closes. The launchers and `--kiosk` autostart start it automatically.
Run it standalone if you launch the browser yourself: `./keepawake.sh &`.

## Notes

- Viewer assets are downloaded by `fetch-viewer.sh` and live in `site/`, which is
  **git-ignored** (we don't redistribute datronicsoft's files). `install.sh`
  fetches them automatically.
- Give the Windows PC a **static IP or DHCP reservation** so the address (and the
  `--ip` auto-connect) stays valid.
- Default port is `8899`; override with `--port`.
