#!/bin/sh
# A click on a surface that hides as it's pressed (CabBar's launcher and
# carousel: over the whole screen, bar and all, closed by a click on them):
# the letting go given to what's under the pointer then (the bar), so the
# program knows the button's up; else it thought it still held, and its
# next press, on the bar, did nothing (a click that did nothing, one that
# showed, one that hid, over and over).
# Skipped without Cabby's gui library (SDL 3).
#
#   tests/cover.sh ./cabpatch
set -eu

[ -f "$(dirname "$(command -v cabby)")/lib/gui.link" ] || [ -f /usr/local/lib/cabby/gui.link ] || {
	echo "skip cover (no Cabby gui library)"
	exit 0
}
. "$(dirname "$0")/lib.sh"
HERE=$(cd "$(dirname "$0")" && pwd)
export SDL_VIDEO_DRIVER=wayland LIBGL_ALWAYS_SOFTWARE=1
cabby -c "$HERE/cover/cover.cby" -o "$XDG_RUNTIME_DIR/cover"
OUT=$XDG_RUNTIME_DIR/cover.log
said() {
	echo "--- layers"; msg layers 2>/dev/null || true
	echo "--- cover"; cat "$OUT" 2>/dev/null
}
# until the program has said a line this many times (5 seconds at most)
said_times() {
	n=0
	while [ "$n" -lt 50 ]; do
		[ "$(grep -c "^$1" "$OUT" 2>/dev/null || true)" -ge "$2" ] && return 0
		sleep 0.1
		n=$((n + 1))
	done
	said
	fail "waited for '$1' $2 times"
}
click() {
	msg button down >/dev/null
	sleep 0.1
	msg button up >/dev/null
	sleep 0.4
}

msg spawn "$XDG_RUNTIME_DIR/cover 2>$OUT" >/dev/null
# (the bar up: its layer surface there, and drawn)
n=0
until msg layers 2>/dev/null | grep -q "^bar "; do
	[ "$n" -lt 50 ] || { said; fail "the bar never came"; }
	sleep 0.1
	n=$((n + 1))
done
sleep 1
# the pointer on the bar, near its left end
msg pointer 100 20 >/dev/null
sleep 0.2
click
said_times "clicked bar" 1
# (the cover up over it)
n=0
until msg layers 2>/dev/null | grep -q "^cover "; do
	[ "$n" -lt 50 ] || { said; fail "the cover never came"; }
	sleep 0.1
	n=$((n + 1))
done
sleep 0.5
# on the cover (over the bar): it hides as it's pressed
click
said_times "clicked cover" 1
sleep 0.3
# the bar again: this click counts (it did nothing before)
click
said_times "clicked bar" 2
# and once more: the cover hidden by it, a third bar click
sleep 0.5
click
said_times "clicked cover" 2
click
said_times "clicked bar" 3
echo "ok cover"
