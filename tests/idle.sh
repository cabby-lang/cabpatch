#!/bin/sh
# Idling held off only by a window on a screen that asks (a film playing:
# idle-inhibit), as Sway has it: not by a window that doesn't (a bar, any
# Cabby program's), nor by one on a workspace not shown. Skipped without
# Cabby's gui library (SDL 3).
#
#   tests/idle.sh ./cabpatch
set -eu

[ -f "$(dirname "$(command -v cabby)")/lib/gui.link" ] || [ -f /usr/local/lib/cabby/gui.link ] || {
	echo "skip idle (no Cabby gui library)"
	exit 0
}
STYLE=cabby
. "$(dirname "$0")/lib.sh"
HERE=$(cd "$(dirname "$0")" && pwd)
export SDL_VIDEO_DRIVER=wayland LIBGL_ALWAYS_SOFTWARE=1
cabby -c "$HERE/idle/awake.cby" -o "$XDG_RUNTIME_DIR/awake"

# a window that lets it idle: nothing holds it off
msg spawn "AWAKE=no $XDG_RUNTIME_DIR/awake" >/dev/null
wait_for 1
sleep 0.5
! msg idle | grep -q "^held off" || fail "a window that lets it idle holds it off: $(msg idle)"
msg idle | grep -q "^idle for [0-9]* seconds$" || fail "idle: how long's said: $(msg idle)"
msg close >/dev/null
sleep 0.5

# one that asks: held off while it's shown, not once its workspace isn't
msg spawn "$XDG_RUNTIME_DIR/awake" >/dev/null
wait_for 1
sleep 0.5
msg idle | grep -q "^held off by awake$" || fail "a window that keeps the screen on holds it off: $(msg idle)"
msg move 2 >/dev/null
sleep 0.2
! msg idle | grep -q "^held off" || fail "a window on a workspace not shown holds it off: $(msg idle)"
# (so idling's steps come, as nothing's pressed)
msg idle 1 touch "$XDG_RUNTIME_DIR/idled" >/dev/null
n=0
until [ -f "$XDG_RUNTIME_DIR/idled" ]; do
	[ "$n" -lt 40 ] || fail "idle 1 COMMAND: not done with the window on workspace 2"
	sleep 0.1
	n=$((n + 1))
done
msg workspace 2 >/dev/null
sleep 0.2
msg idle | grep -q "^held off by awake$" || fail "its workspace shown again: held off: $(msg idle)"
echo "ok   idle: held off only by a window on a screen that asks"

# what happened as it started, and when
msg startup | grep -q "^ *0\.[0-9][0-9] Cabpatch started$" || fail "startup: Cabpatch started: $(msg startup)"
msg startup | grep -q " config.cby run$" || fail "startup: the config run: $(msg startup)"
msg startup | grep -q " a window: awake$" || fail "startup: a program's first window: $(msg startup)"
[ "$(msg startup | grep -c " a window: awake$")" = 1 ] || fail "startup: a program's first window only: $(msg startup)"
echo "ok   startup: what happened as it started, and when"
