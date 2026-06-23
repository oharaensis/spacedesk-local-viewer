#!/bin/bash
# Keep the screen awake (no blanking, no auto-lock) while a spacedesk viewer
# browser is open. On Mint/XFCE the lock is light-locker, triggered by the X
# screensaver firing; disabling the X saver while the browser runs prevents it.
# When the browser closes, the previous screensaver setting is restored.
export DISPLAY="${DISPLAY:-:0}"
export XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"

browser_running() {
  pgrep -x opera   >/dev/null 2>&1 || \
  pgrep -x firefox >/dev/null 2>&1 || \
  pgrep -x chrome  >/dev/null 2>&1 || \
  pgrep -x chromium >/dev/null 2>&1
}

restore() { xset s on 2>/dev/null; }
trap restore EXIT INT TERM

# wait up to ~20s for the browser to appear after launch
for _ in $(seq 1 20); do browser_running && break; sleep 1; done

# hold the screen awake as long as the browser is open
while browser_running; do
  xset s off 2>/dev/null          # disable X screensaver (=> light-locker won't lock)
  xset s reset 2>/dev/null        # poke the idle timer
  xdg-screensaver reset 2>/dev/null
  sleep 50
done
