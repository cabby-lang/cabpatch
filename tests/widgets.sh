#!/bin/sh
# Widgets: Cabby programs on the desktop, under the windows. A widget
# wanted (msg widget, as config.cby's cabpatch.widget) is started once the
# config's run is done (msg note config.cby done): a panel on the bottom
# layer, where it's told (CABBY_WIDGET_AT); listed by msg widgets. One no
# longer wanted is stopped when the config's run again (a reload); one put
# in config.cby, started where it says. One that isn't there: said.
#
#   tests/widgets.sh ./cabpatch
set -eu

# (the widgets' windows on Cabpatch's own display, and found in the test's folder)
export SDL_VIDEO_DRIVER=wayland
WIDGETS=$(mktemp -d)
export CABPATCH_WIDGETS=$WIDGETS
cat >"$WIDGETS/tick.cby" <<'CBY'
use widgets

object tick : gui.window {
	gui.canvas C

	void build {
		set_title "tick"
		widgets.place self, "top right"
		set_size 120, 60
		C = add_canvas 0, 0
		C.on_draw draw
	}

	void draw {
		double W = (double)C.width
		double H = (double)C.height
		look.card_at C, 0.0, 0.0, W, H
	}
}

int main {
	tick T
	T.run
	return 0
}
CBY

. "$(dirname "$0")/lib.sh"
trap 'rm -rf "$WIDGETS"; finish' EXIT

case $(msg widget top-right no-such-widget) in "no widget 'no-such-widget'"*) ;; *) fail "a widget that isn't there: said" ;; esac
echo "ok   a widget that isn't there: said"

[ -z "$(msg widget top-right-40 tick)" ] || fail "a widget wanted: $(msg widget top-right-40 tick)"
msg note config.cby done >/dev/null
n=0
until msg layers | grep -q '^tick bottom 1120 40 120 60$'; do
	[ "$n" -lt 100 ] || fail "the widget, on the bottom layer at the top right, 40 in: $(msg layers)"
	sleep 0.1
	n=$((n + 1))
done
echo "ok   started once the config's run was done: on the bottom layer, where it was told"
msg widgets | grep -q "^top right 40 $WIDGETS/tick.cby$" || fail "msg widgets: $(msg widgets)"
echo "ok   listed by msg widgets"
msg note config.cby done >/dev/null
sleep 0.5
[ "$(pgrep -fc "cabby $WIDGETS/tick.cby" || true)" = 1 ] || fail "wanted again, running: one of it, not two: $(pgrep -fa tick.cby || true)"
echo "ok   wanted again while it runs: not started again"
msg reload >/dev/null
n=0
while msg layers | grep -q '^tick '; do
	[ "$n" -lt 150 ] || fail "a config run without it (a reload): stopped"
	sleep 0.1
	n=$((n + 1))
done
echo "ok   a config run without it (a reload): stopped"

# in config.cby, at the bottom left: a reload starts it there
sed -i 's|^\treturn 0$|\tcabpatch.widget "tick", "bottom left"\n\treturn 0|' "$CONFIG/config.cby"
msg reload >/dev/null
n=0
until msg layers | grep -q '^tick bottom [0-9]* [0-9]* 120 60$' && msg widgets | grep -q "^bottom left $WIDGETS/tick.cby$"; do
	[ "$n" -lt 150 ] || fail "config.cby's widget, at the bottom left: $(msg layers) / $(msg widgets)"
	sleep 0.1
	n=$((n + 1))
done
echo "ok   one in config.cby: started where it says, by a reload"
sed -i '/cabpatch.widget "tick"/d' "$CONFIG/config.cby"
msg reload >/dev/null
n=0
while msg layers | grep -q '^tick '; do
	[ "$n" -lt 150 ] || fail "taken out of config.cby: stopped by a reload"
	sleep 0.1
	n=$((n + 1))
done
echo "ok   taken out of config.cby: stopped by the next reload"
echo "all passed"
