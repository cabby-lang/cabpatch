#!/bin/sh
# Desktop style: Cabpatch started with --style desktop, so its first
# config.cby is Desktop style's; windows float, each a little along from
# the last; fill and back, minimise and raise, cycle; and the mouse: a
# title's – and □, a double click on it, an edge dragged.
#
#   tests/desktop.sh ./cabpatch
set -eu

STYLE=desktop
. "$(dirname "$0")/lib.sh"

grep -q 'cabpatch.style "desktop"' "$CONFIG/config.cby" || fail "--style desktop writes the Desktop config: $(head -3 "$CONFIG/config.cby")"
cabby --check "$CONFIG/config.cby" || fail "the Desktop config checks"
wait_until "style?" '^desktop 10 34$'
grep -q 'spawn_once "cabbar dock"' "$CONFIG/config.cby" || fail "the Desktop config starts the dock"
grep -q '^	cabpatch.spawn_once "cabbar wallpaper ' "$CONFIG/config.cby" || fail "the Desktop config starts the wallpaper (the icons are on it)"
echo "ok   --style desktop: its config, and the style (corners 10, titles 34 high)"

# where a window is: X Y W H
box() { msg windows | grep "^$1 " | { read -r _ _ X Y W H _; echo "$X $Y $W $H"; }; }
focused() { msg windows | grep ' focused' | cut -d' ' -f1; }

msg spawn foot --app-id one >/dev/null
wait_for 1
msg spawn foot --app-id two >/dev/null
wait_for 2
msg windows | grep -q '^one .* floating' && msg windows | grep -q '^two .* floating' || fail "new windows float: $(msg windows)"
[ "$(box one)" != "$(box two)" ] || fail "the second isn't right over the first: $(box one) / $(box two)"
[ "$(focused)" = two ] || fail "the new one has the keys: $(focused)"
echo "ok   windows float, the second down and along from the first"

Was=$(box two)
msg fill >/dev/null
msg windows | grep -q '^two .* filled' || fail "fill: $(msg windows)"
set -- $(box two)
SCREEN_W=$(msg screens | head -1 | awk '{ print $4 }')
[ "$1" -le 10 ] && [ "$3" -ge $((SCREEN_W - 12)) ] || fail "fill fills the screen ($SCREEN_W wide): $* ($(msg screens))"
msg fill >/dev/null
[ "$(box two)" = "$Was" ] || fail "fill again: back where it was ($Was): $(box two)"
echo "ok   fill, and back"

msg minimise >/dev/null
msg windows | grep -q '^two .* minimised' || fail "minimise: $(msg windows)"
[ "$(focused)" = one ] || fail "minimised: the keys to the other: $(focused)"
msg raise two >/dev/null
! msg windows | grep -q minimised || fail "raise: back: $(msg windows)"
[ "$(focused)" = two ] || fail "raise: it has the keys: $(focused)"
[ "$(msg raise nothing)" = "no such window" ] || fail "raise, no such program: $(msg raise nothing)"
echo "ok   minimise, and raise"

msg cycle >/dev/null
[ "$(focused)" = one ] || fail "cycle: $(focused)"
msg cycle prev >/dev/null
[ "$(focused)" = two ] || fail "cycle prev: $(focused)"
echo "ok   cycle"

# the mouse: two's title (B 2, the ✕ the last 32, □ the 32 before, – the 30 before that)
# (after a moment: a window filled, or back, slides there)
click() { sleep 0.4; msg pointer "$1" "$2" >/dev/null; msg button down >/dev/null; msg button up >/dev/null; }
# (twice, quickly)
twice() { sleep 0.4; for _ in 1 2; do msg pointer "$1" "$2" >/dev/null; msg button down >/dev/null; msg button up >/dev/null; done; }
set -- $(box two)
X=$1 Y=$2 W=$3 H=$4
click $((X + W - 2 - 48)) $((Y + 12))
msg windows | grep -q '^two .* filled' || fail "□ clicked fills: $(msg windows)"
set -- $(box two)
click $(($1 + $3 - 2 - 48)) $(($2 + 12))
[ "$(box two)" = "$X $Y $W $H" ] || fail "□ again: back: $(box two)"
sleep 0.5
twice $((X + 40)) $((Y + 12))
msg windows | grep -q '^two .* filled' || fail "a double click on the title fills: $(msg windows)"
msg fill >/dev/null
click $((X + 40)) $((Y + 12))
! msg windows | grep -q '^two .* filled' || fail "one click (slowly after) doesn't: $(msg windows)"
click $((X + W - 2 - 79)) $((Y + 12))
msg windows | grep -q '^two .* minimised' || fail "– clicked puts it away: $(msg windows)"
msg raise two >/dev/null
echo "ok   a title's □ and –, and a double click"

# the right edge, held and dragged: wider
sleep 0.4
set -- $(box two)
X=$1 Y=$2 W=$3 H=$4
msg pointer $((X + W - 1)) $((Y + H / 2)) >/dev/null
msg button down >/dev/null
msg pointer $((X + W + 99)) $((Y + H / 2)) >/dev/null
msg button up >/dev/null
set -- $(box two)
[ "$1" = "$X" ] && [ "$3" -ge $((W + 90)) ] || fail "the right edge dragged: wider ($X $Y $W $H): $*"
echo "ok   an edge dragged resizes"

# minimal again: no floating for new ones
msg style cabby >/dev/null
msg spawn foot --app-id three >/dev/null
wait_for 3
! msg windows | grep -q '^three .* floating' || fail "Cabby style: a new window tiles: $(msg windows)"
echo "ok   Cabby style again: new windows tile"
