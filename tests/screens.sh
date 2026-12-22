#!/bin/sh
# Two screens: each shows a workspace of its own, windows open on the
# screen being worked on, the focus and windows move between screens, and
# a subscriber is told of the changes.
#
#   tests/screens.sh ./cabpatch
set -eu

SCREENS=2
. "$(dirname "$0")/lib.sh"

[ "$(msg screens | grep -c .)" = 2 ] || fail "two screens: $(msg screens)"
# (named as wlroots announced them: the left one, at 0 0, is FIRST)
FIRST=$(msg screens | awk '$2 == 0 { print $1 }')
SECOND=$(msg screens | awk '$2 != 0 { print $1 }')
msg screens | grep -q "^$FIRST 0 0 [0-9]* [0-9]* 1 focused\$" || fail "the first shows workspace 1: $(msg screens)"
msg screens | grep -q "^$SECOND [0-9]* 0 [0-9]* [0-9]* 2\$" || fail "the second, beside it, shows 2: $(msg screens)"
WIDE=$(msg screens | awk '$2 != 0 { print $2 }')
echo "ok   two screens side by side, workspaces 1 and 2 ($WIDE pixels apart)"

# told of changes, as a bar would be
"$CABPATCH" msg subscribe >"$XDG_RUNTIME_DIR/told" 2>&1 &
TOLD=$!
n=0
until grep -q subscribed "$XDG_RUNTIME_DIR/told" 2>/dev/null; do
	[ "$n" -lt 50 ] || fail "subscribe: $(cat "$XDG_RUNTIME_DIR/told")"
	sleep 0.1
	n=$((n + 1))
done

msg spawn foot --app-id one >/dev/null
wait_for 1
set -- $(msg windows)
[ "$1 $2" = "one 1" ] && [ "$3" -lt "$WIDE" ] || fail "one opens on the first screen: $*"
echo "ok   a window on the first screen"

msg screen next >/dev/null
msg screens | grep -q "^$SECOND .* focused\$" || fail "screen next: $(msg screens)"
msg spawn foot --app-id two >/dev/null
wait_for 2
set -- $(msg windows | grep '^two ')
[ "$2" = 2 ] && [ "$3" -ge "$WIDE" ] || fail "two opens on the second screen: $*"
msg windows | grep -q '^two .* focused' || fail "two has the focus: $(msg windows)"
echo "ok   screen next, and a window there"

msg workspaces | grep -q "^1 $FIRST shown 1\$" || fail "workspaces: $(msg workspaces)"
msg workspaces | grep -q "^2 $SECOND focused 1\$" || fail "workspaces: $(msg workspaces)"
echo "ok   workspaces: each screen's, and which is worked on"

msg workspace 1 >/dev/null
msg screens | grep -q "^$FIRST .* 1 focused\$" || fail "workspace 1, shown on the first screen, goes there: $(msg screens)"
msg windows | grep -q '^one .* focused' || fail "and focuses its window: $(msg windows)"
echo "ok   workspace 1 (shown on the other screen) goes to that screen"

msg workspace 3 >/dev/null
msg screens | grep -q "^$FIRST .* 3 focused\$" || fail "workspace 3 on the first screen: $(msg screens)"
msg workspaces | grep -q '^1 - hidden 1$' || fail "workspace 1 is hidden, its window kept: $(msg workspaces)"
msg workspace 1 >/dev/null
echo "ok   workspace 3 in its place, and back"

msg screen next >/dev/null
msg move screen prev >/dev/null
set -- $(msg windows | grep '^two ')
[ "$2" = 1 ] && [ "$3" -lt "$WIDE" ] || fail "move screen prev: two to the first screen's workspace: $*"
msg workspaces | grep -q "^1 $FIRST shown 2\$" || fail "both on workspace 1: $(msg workspaces)"
echo "ok   move screen prev"

# (a bar's workspace clicked: its screen said first, the one the pointer's on;
# the pointer stays where it is. Another screen: to its middle)
msg pointer 40 30 >/dev/null
msg screen "$FIRST" >/dev/null
[ "$(msg pointer?)" = "40 30" ] || fail "screen FIRST, the pointer on it, leaves the pointer: $(msg pointer?)"
msg screen next >/dev/null
set -- $(msg pointer?)
[ "$1" -ge "$WIDE" ] || fail "screen next moves the pointer there: $*"
msg screen prev >/dev/null
echo "ok   the pointer stays put when its own screen's chosen"

case $(msg screen nowhere) in "no such screen"*) ;; *) fail "an unknown screen is answered" ;; esac
echo "ok   an unknown screen"

kill "$TOLD" 2>/dev/null || true
[ "$(grep -c '^workspaces$' "$XDG_RUNTIME_DIR/told")" -ge 3 ] || fail "the subscriber was told: $(cat "$XDG_RUNTIME_DIR/told")"
msg version >/dev/null || fail "Cabpatch carries on after a subscriber goes"
echo "ok   a subscriber is told of changes, and can go"

# tell: to the programs listening for things to do; else done another way
msg tell launcher else spawn touch "$XDG_RUNTIME_DIR/instead" >/dev/null
n=0
until [ -f "$XDG_RUNTIME_DIR/instead" ]; do
	[ "$n" -lt 50 ] || fail "tell, with nothing listening: else spawn"
	sleep 0.1
	n=$((n + 1))
done
"$CABPATCH" msg subscribe tells >"$XDG_RUNTIME_DIR/tells" 2>&1 &
n=0
until grep -q subscribed "$XDG_RUNTIME_DIR/tells" 2>/dev/null; do
	[ "$n" -lt 50 ] || fail "subscribe tells: $(cat "$XDG_RUNTIME_DIR/tells")"
	sleep 0.1
	n=$((n + 1))
done
rm -f "$XDG_RUNTIME_DIR/instead"
msg tell launcher else spawn touch "$XDG_RUNTIME_DIR/instead" >/dev/null
sleep 0.5
grep -q '^tell launcher$' "$XDG_RUNTIME_DIR/tells" || fail "tell launcher: told ($(cat "$XDG_RUNTIME_DIR/tells"))"
[ ! -f "$XDG_RUNTIME_DIR/instead" ] || fail "tell, with one listening: nothing else done"
echo "ok   tell: to the one listening, at once; with none, else is done"

# a screen's mode and scale, and what a settings program's told of them
msg outputs | grep -q "^$FIRST 0 0 [0-9]* [0-9]* 1 [0-9]*x[0-9]*@[0-9.]* - " || fail "outputs: $(msg outputs)"
msg output "$FIRST" mode 1280x720@60 >/dev/null
msg outputs | grep -q "^$FIRST 0 0 1280 720 1 1280x720@60 " || fail "output NAME mode: $(msg outputs)"
msg output "$FIRST" scale 2 >/dev/null
msg screens | grep -q "^$FIRST 0 0 640 360 " || fail "output NAME scale 2: laid out at half its size: $(msg screens)"
msg outputs | grep -q "^$FIRST 0 0 640 360 2 1280x720@60 " || fail "outputs, scaled: $(msg outputs)"
msg output "$FIRST" scale 1.25 >/dev/null
msg outputs | grep -q "^$FIRST 0 0 1024 576 1.25 " || fail "output NAME scale 1.25: $(msg outputs)"
case $(msg output "$FIRST" mode big) in "output NAME mode"*) ;; *) fail "a mode that isn't one is answered" ;; esac
case $(msg output "$FIRST" scale 9) in "output NAME scale"*) ;; *) fail "a scale too big is answered" ;; esac
echo "ok   a screen's mode and scale (output NAME mode, scale), and msg outputs"

# a screen turned: laid out the other way round; and where a tablet's pen
# goes (no tablet here: none said)
msg output "$FIRST" scale 1 >/dev/null
msg output "$FIRST" transform 90 >/dev/null
msg outputs | grep -q "^$FIRST 0 0 720 1280 1 1280x720@60 - 90 " || fail "output NAME transform 90: turned: $(msg outputs)"
msg output "$FIRST" transform 0 >/dev/null
msg outputs | grep -q "^$FIRST 0 0 1280 720 1 1280x720@60 - 0 " || fail "output NAME transform 0: as it was: $(msg outputs)"
case $(msg output "$FIRST" transform 45) in "output NAME transform"*) ;; *) fail "a turn that isn't one is answered" ;; esac
[ -z "$(msg pen_screen "$FIRST")" ] && [ -z "$(msg touch_screen auto)" ] || fail "pen_screen, touch_screen taken"
[ -z "$(msg inputs)" ] || fail "no tablets here: $(msg inputs)"
echo "ok   a screen turned (output NAME transform), and pen_screen and touch_screen"

msg exit >/dev/null || true
n=0
while kill -0 "$PID" 2>/dev/null; do
	[ "$n" -lt 50 ] || fail "exit did not stop it"
	sleep 0.1
	n=$((n + 1))
done
PID=
echo "ok   exit"
echo "all passed"
