#!/bin/sh
# X11 programs (XWayland): xeyes, an X program, shown as a window, tiled
# beside a Wayland one, focused, made fullscreen and closed (in Cabby
# style, with a header of Cabpatch's).
#
#   tests/xwayland.sh ./cabpatch
set -eu

command -v Xwayland >/dev/null || { echo "skip xwayland (no Xwayland)"; exit 0; }
command -v xeyes >/dev/null || { echo "skip xwayland (no xeyes)"; exit 0; }
STYLE=cabby
. "$(dirname "$0")/lib.sh"
# (master and stack: the new window on the left; tests/smart.sh has the smart layout)
msg layout master >/dev/null

State=$(msg "xwayland?")
case $State in
on\ :*) echo "ok   XWayland on ($State)" ;;
*"built without"*) echo "skip xwayland (wlroots here was built without it)"; exit 0 ;;
*) fail "xwayland? said: $State" ;;
esac

msg spawn foot --app-id waylandone >/dev/null
wait_for 1
msg spawn xeyes >/dev/null
n=0
until msg windows | grep -qi '^xeyes '; do
	[ "$n" -lt 400 ] || fail "xeyes never came: $(msg windows)"
	sleep 0.1
	n=$((n + 1))
done
echo "ok   an X program's window (xeyes) shown"
wait_for 2
Eyes=$(msg windows | grep -i '^xeyes ')
case $Eyes in *focused*) echo "ok   and focused" ;; *) fail "xeyes not focused: $Eyes" ;; esac
# tiled: the two side by side, the new one the master (on the left)
X=$(echo "$Eyes" | cut -d' ' -f3)
Other=$(msg windows | grep '^waylandone ' | cut -d' ' -f3)
[ "$X" -lt "$Other" ] || fail "xeyes not tiled first: $(msg windows)"
echo "ok   tiled beside a Wayland window"
msg fullscreen >/dev/null
wait_until windows -i '^xeyes .* fullscreen'
echo "ok   made fullscreen"
msg fullscreen >/dev/null
msg close >/dev/null
wait_for 1
echo "ok   closed"
msg exit >/dev/null || true
n=0
while kill -0 "$PID" 2>/dev/null; do
	[ "$n" -lt 100 ] || fail "exit with XWayland"
	sleep 0.1
	n=$((n + 1))
done
PID=
echo "all passed"
