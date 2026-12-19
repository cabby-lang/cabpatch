#!/bin/sh
# Tabs and stacking (smart tiling): two windows side by side made tabs,
# one shown and one hidden, their bar above; left and right between them;
# a new window another tab; stacked; a tab clicked; a split again; and a
# fullscreen window back in its place after.
#
#   SHOTS=dir tests/tabs.sh ./cabpatch
set -eu

STYLE=cabby
. "$(dirname "$0")/lib.sh"
SHOTS=${SHOTS:-}

msg layout smart >/dev/null
at() { msg windows | grep "^$1 " | cut -d' ' -f3-6; }
y() { at "$1" | cut -d' ' -f2; }
has() { msg windows | grep "^$1 " | grep -q " $2"; }
open() {
	Had=$(lines_of "$(msg windows)")
	msg spawn foot --app-id "$1" >/dev/null
	wait_for $((Had + 1))
	sleep 0.2
}
shot() {
	[ -n "$SHOTS" ] && command -v grim >/dev/null || return 0
	sleep 0.5
	grim "$SHOTS/$1.png" 2>/dev/null && echo "     (a picture: $1.png)"
}

open a
msg pointer 900 300 >/dev/null
open b
Before=$(y b)
msg tabs >/dev/null
sleep 0.2
has b tabbed && has a tabbed && has a hidden && ! has b hidden || fail "tabs: a and b in them, b shown: $(msg windows)"
[ "$(y b)" -gt "$Before" ] || fail "tabs: their bar above the window: b at $(at b), before at y $Before"
echo "ok   tabs: the two in one place, the focused one shown, the bar above it"

msg focus left >/dev/null
has b hidden && ! has a hidden && msg windows | grep -q "^a .* focused" || fail "focus left: the tab before, shown: $(msg windows)"
echo "ok   focus left: the tab before shown, with the keys"

open c
has c tabbed && ! has c hidden && has a hidden && has b hidden || fail "a new window in tabs: another tab, shown: $(msg windows)"
echo "ok   a new window: another tab, shown"
shot tabs

Tabbed=$(y c)
msg stacking >/dev/null
sleep 0.2
[ "$(y c)" -gt "$Tabbed" ] || fail "stacking: a row for each above, not one bar: $Tabbed, then $(y c)"
# the first row (the bar's top, a gap down) clicked: a shown
set -- $(at c)
msg pointer $(( $1 + 40 )) 20 >/dev/null
msg button down >/dev/null
msg button up >/dev/null
sleep 0.2
! has a hidden && has c hidden || fail "a stacked tab clicked: shown: $(msg windows)"
echo "ok   stacked: a row each, and the first clicked shown"
shot stacked

msg stacking >/dev/null
sleep 0.2
! msg windows | grep -q " tabbed" || fail "stacking again: a split again: $(msg windows)"
echo "ok   said again: a split again"

# a fullscreen window back where it was
msg focus right >/dev/null 2>&1 || true
Where=$(msg windows | grep ' focused' | cut -d' ' -f1)
Was=$(at "$Where")
msg fullscreen >/dev/null
msg fullscreen >/dev/null
sleep 0.2
[ "$(at "$Where")" = "$Was" ] || fail "fullscreen and back: $Where in its place: $Was, then $(at "$Where")"
echo "ok   fullscreen, and back in its place"
echo "all passed"
