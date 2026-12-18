#!/bin/sh
# Drag and drop between programs: two windows (Cabby's, tests/dnd), the
# button pressed in one (msg button down), held as the pointer goes out of
# it, which is still told where the pointer is (a button held keeps it),
# so it begins a drag (Wayland's start_drag, for that press's serial);
# the pointer over the other, and let go: its files dropped there.
# Skipped without Cabby's gui library (SDL 3).
#
#   tests/dnd.sh ./cabpatch
set -eu

[ -f "$(dirname "$(command -v cabby)")/lib/gui.link" ] || [ -f /usr/local/lib/cabby/gui.link ] || {
	echo "skip dnd (no Cabby gui library)"
	exit 0
}
# (Cabby style: Cabpatch draws the titles; in the minimal one an SDL window
# is told to draw its own, and with libdecor it may never come)
STYLE=cabby
. "$(dirname "$0")/lib.sh"
HERE=$(cd "$(dirname "$0")" && pwd)
export DRAG_FROM=$XDG_RUNTIME_DIR/files SDL_VIDEO_DRIVER=wayland LIBGL_ALWAYS_SOFTWARE=1
mkdir -p "$DRAG_FROM"
touch "$DRAG_FROM/hello.txt" "$DRAG_FROM/b c.txt"
cabby -c "$HERE/dnd/source.cby" -o "$XDG_RUNTIME_DIR/source"
cabby -c "$HERE/dnd/taker.cby" -o "$XDG_RUNTIME_DIR/taker"
said() {
	echo "--- windows"; msg windows
	echo "--- source"; cat "$XDG_RUNTIME_DIR/source.log" 2>/dev/null
	echo "--- taker"; cat "$XDG_RUNTIME_DIR/taker.log" 2>/dev/null
}
middle() {
	msg windows | grep "^$1 " | { read -r _ _ X Y W H _; echo "$((X + W / 2)) $((Y + H / 2))"; }
}
# One drag, from the source's middle to the taker's; true if the taker
# says it's dropped. (SDL, taking a drop, waits a few milliseconds for the
# files and then gives up: a slow machine, as CI's, sometimes misses it.
# So it's tried three times, both windows fresh each time.)
drag_once() {
	rm -f "$XDG_RUNTIME_DIR/source.log" "$XDG_RUNTIME_DIR/taker.log"
	msg spawn "DRAG_FROM=$DRAG_FROM $XDG_RUNTIME_DIR/source 2>$XDG_RUNTIME_DIR/source.log" >/dev/null
	wait_for 1
	msg spawn "CABBY_DEBUG=drops $XDG_RUNTIME_DIR/taker 2>$XDG_RUNTIME_DIR/taker.log" >/dev/null
	wait_for 2
	sleep 1
	msg pointer $(middle source) >/dev/null
	sleep 0.2
	msg button down >/dev/null
	sleep 0.2
	# (from its middle to the other's, a quarter at a time: out past its
	# edge, where it's still told, the button held)
	set -- $(middle source) $(middle taker)
	for Part in 1 2 3 4; do
		msg pointer $(($1 + ($3 - $1) * Part / 4)) $(($2 + ($4 - $2) * Part / 4)) >/dev/null
		sleep 0.25
	done
	sleep 0.3
	msg button up >/dev/null
	n=0
	until grep -q "dropped:" "$XDG_RUNTIME_DIR/taker.log" 2>/dev/null; do
		[ "$n" -lt 50 ] || return 1
		sleep 0.1
		n=$((n + 1))
	done
}
Try=1
until drag_once; do
	[ "$Try" -lt 3 ] || { said; fail "the drop never came (three tries)"; }
	echo "     (try $Try: the drop never came; again)"
	said | sed 's/^/     | /'
	pkill -f "$XDG_RUNTIME_DIR/source" || true
	pkill -f "$XDG_RUNTIME_DIR/taker" || true
	wait_for 0
	Try=$((Try + 1))
done
grep -q "drag began: true" "$XDG_RUNTIME_DIR/source.log" || { said; fail "the drag began, out past the window's edge"; }
echo "ok   a button held keeps the pointer the window's, out past its edge: a drag begun there"
grep -qF "dropped: $DRAG_FROM/hello.txt | $DRAG_FROM/b c.txt" "$XDG_RUNTIME_DIR/taker.log" || { said; fail "both files dropped on the other window"; }
echo "ok   dropped on another window: its files there"
n=0
until grep -q "drag over:" "$XDG_RUNTIME_DIR/source.log" 2>/dev/null; do
	[ "$n" -lt 30 ] || { said; fail "the first told it's over"; }
	sleep 0.1
	n=$((n + 1))
done
grep -q "drag over: copy" "$XDG_RUNTIME_DIR/source.log" || { said; fail "taken as a copy"; }
echo "ok   and the window it came from told it's taken"
msg exit >/dev/null || true
echo "all passed"
