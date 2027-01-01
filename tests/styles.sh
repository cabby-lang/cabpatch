#!/bin/sh
# The two styles a first start offers, and the commands their configs use:
# Cabpatch started with --style cabby, so its first config.cby is the Cabby
# one; windows with Cabpatch's own titles and round corners, then the
# minimal style; and pictures of both (with grim, if it's here, into
# SHOTS).
#
#   SHOTS=dir tests/styles.sh ./cabpatch
set -eu

STYLE=cabby
. "$(dirname "$0")/lib.sh"
SHOTS=${SHOTS:-}

grep -q 'cabpatch.style "cabby"' "$CONFIG/config.cby" || fail "--style cabby writes the Cabby config: $(head -3 "$CONFIG/config.cby")"
cabby --check "$CONFIG/config.cby" || fail "the Cabby config checks"
grep -q "this computer's, worked out by Cabpatch" "$CONFIG/config.cby" || fail "the config has this computer's part"
# (Cabemu, else foot, else $TERMINAL, else the first of the rest this
# computer has: foot here)
WANT=
for T in cabemu foot; do
	command -v "$T" >/dev/null && { WANT=$T; break; }
done
[ -n "$WANT" ] || WANT=${TERMINAL:-}
[ -n "$WANT" ] || for T in alacritty kitty wezterm ghostty gnome-terminal konsole xfce4-terminal xterm; do
	command -v "$T" >/dev/null && { WANT=$T; break; }
done
grep -q "^	Terminal = \"$WANT\"" "$CONFIG/config.cby" || fail "the terminal found: $WANT ($(grep Terminal "$CONFIG/config.cby"))"
echo "ok   --style cabby: the first config.cby is Cabby style's, with this computer's part ($WANT, found)"
# a Sway config's left alone: Cabpatch's first config is its own
mkdir -p "$XDG_CONFIG_HOME/sway"
cat >"$XDG_CONFIG_HOME/sway/config" <<'SWAY'
set $mod Mod1
set $vol pactl set-sink-volume @DEFAULT_SINK@
input "type:keyboard" {
    xkb_layout "us,gr"
    xkb_variant ",polytonic"
    xkb_options "grp:ctrl_space_toggle"
}
output HDMI-1 pos 1920 0
output eDP-1 mode 1920x1080@60.000Hz scale 1.5
bindsym XF86AudioRaiseVolume exec $vol +10%
SWAY
PRINTED=$("$CABPATCH" --print-config minimal)
! echo "$PRINTED" | grep -q 'us,gr\|HDMI-1\|+10%' || fail "a Sway config taken in: $(echo "$PRINTED" | grep 'us,gr\|HDMI-1\|+10%')"
echo "$PRINTED" | grep -q 'cabpatch.idle 300, "lock"' || fail "Cabpatch's own idling: $(echo "$PRINTED" | grep idle)"
echo "ok   --print-config: Cabpatch's own, a Sway config left alone"

# (the config runs in the background: until it's set the style)
wait_until "style?" '^cabby 6 30$'
echo "ok   the config ran: Cabby style, corners 6, headers 30 high"
# the colours: the config's schemes, daylight and mocha, the dark style
# (dark, the first time) showing mocha; switched, the look's daylight's,
# kept for next time; a scheme alone, always it
LOOK=$XDG_CONFIG_HOME/cabby/look
msg "dark?" | grep -q '^on daylight mocha$' || fail "the config's schemes, dark first: $(msg 'dark?')"
grep -q '^card #1e1e2e$' "$LOOK" || fail "dark: the look's mocha's: $(grep '^card' "$LOOK")"
msg dark off >/dev/null
grep -q '^card #ffffff$' "$LOOK" && grep -q '^accent #007aff$' "$LOOK" || fail "light: the look's daylight's: $(grep '^card\|^accent' "$LOOK")"
grep -q '^cards yes$' "$LOOK" || fail "the style's shapes kept: $(grep '^cards' "$LOOK")"
[ "$(cat "${XDG_STATE_HOME:-$HOME/.local/state}/cabpatch/style")" = light ] || fail "the light style kept for next time"
msg dark toggle >/dev/null
grep -q '^card #1e1e2e$' "$LOOK" || fail "toggled back to dark: $(grep '^card' "$LOOK")"
msg scheme slate >/dev/null
msg dark off >/dev/null
grep -q '^accent #3584e4$' "$LOOK" || fail "a scheme alone, dark or not: $(grep '^accent' "$LOOK")"
msg scheme nonesuch | grep -q '^scheme daylight|silver|latte|paper|mocha' || fail "a scheme that isn't one: told which there are"
# the light ones besides daylight: silver (the Mac's greys), latte, paper
msg scheme silver mocha >/dev/null
msg dark off >/dev/null
grep -q '^card #f2f2f4$' "$LOOK" && grep -q '^accent #6e6e73$' "$LOOK" || fail "silver: the look's: $(grep '^card\|^accent' "$LOOK")"
msg "dark?" | grep -q '^off silver mocha$' || fail "silver, light: $(msg 'dark?')"
msg scheme latte mocha >/dev/null
grep -q '^card #eff1f5$' "$LOOK" || fail "latte: $(grep '^card' "$LOOK")"
msg scheme paper mocha >/dev/null
grep -q '^accent #3584e4$' "$LOOK" && grep -q '^card #ffffff$' "$LOOK" || fail "paper: $(grep '^card\|^accent' "$LOOK")"
msg dark on >/dev/null
msg scheme daylight mocha >/dev/null
echo "ok   colour schemes: a light one and a dark one, the dark style choosing (kept), the style's shapes kept; silver, latte and paper"
msg keys | grep -q '^Alt+Return spawn' || fail "the config's keys (Alt, as in Sway): $(msg keys | head -3)"
! msg keys | grep -q '^Super+Return' || fail "unbind_all: Cabpatch's own keys gone: $(msg keys | grep Super | head -3)"
msg keys | grep -q '^Alt+0 workspace 10$' || fail "Alt+0: workspace 10: $(msg keys | grep workspace | tail -2)"
echo "ok   the keys are the config's: Alt+Return, Alt+0 for workspace 10, Cabpatch's own unbound"

shot() {
	[ -n "$SHOTS" ] && command -v grim >/dev/null || return 0
	sleep 0.5
	grim "$SHOTS/$1.png" 2>"$XDG_RUNTIME_DIR/grim.log" || { cat "$XDG_RUNTIME_DIR/grim.log"; fail "grim couldn't take a picture"; }
	echo "     (a picture: $1.png)"
}

msg spawn "foot --app-id one --title 'One: a terminal'" >/dev/null
msg spawn "foot --app-id two --title 'Two: another'" >/dev/null
wait_for 2
shot cabby-style

# by direction: two side by side (which is on the left, by where they are)
x_of() { msg windows | grep "^$1 " | cut -d' ' -f3; }
if [ "$(x_of one)" -lt "$(x_of two)" ]; then LEFT=one RIGHT=two; else LEFT=two RIGHT=one; fi
msg focus right >/dev/null
msg windows | grep -q "^$RIGHT .* focused" || fail "focus right: $(msg windows)"
msg focus left >/dev/null
msg windows | grep -q "^$LEFT .* focused" || fail "focus left: $(msg windows)"
msg move right >/dev/null
[ "$(x_of "$LEFT")" -gt "$(x_of "$RIGHT")" ] || fail "move right: $(msg windows)"
echo "ok   focus left and right, move right"

msg float >/dev/null
msg focus toggle >/dev/null
msg windows | grep -q "^$RIGHT .* focused" || fail "focus toggle: to the tiled one: $(msg windows)"
msg focus toggle >/dev/null
msg windows | grep -q "^$LEFT .* focused.*floating\|^$LEFT .*floating.*focused" || fail "focus toggle: back to the floating one: $(msg windows)"
shot cabby-style-floating
msg float >/dev/null
echo "ok   focus toggle, between a floating window and a tiled one"

msg workspace 10 >/dev/null
msg workspaces | grep -q '^10 .* focused' || fail "workspace 10: $(msg workspaces)"
msg workspace 1 >/dev/null
echo "ok   workspace 10"

# workspaces slide (1 to 10: off to the left, and back in from the left),
# and windows a little see-through: told by pixels, with grim
if command -v grim >/dev/null; then
	red() { grim -g "$1,$2 1x1" -t ppm - 2>/dev/null | tail -c 3 | od -An -tu1 | awk '{ print $1 }'; }
	near() { [ $(( $1 - $2 )) -le 3 ] && [ $(( $2 - $1 )) -le 3 ]; }
	# (whether x 3 is ever other than the background while it slides:
	# looked at as often as grim can, for the whole of the slide's 3
	# seconds, as a slower computer may show its first frames of it later,
	# and its grim may take a while for each)
	passed_over() {
		SAW=""
		Began=$(date +%s%N)
		while [ $(( ($(date +%s%N) - Began) / 1000000 )) -lt 2900 ]; do
			R=$(red 3 300)
			SAW="$SAW $R"
			near "$R" "$BG" || return 0
			sleep 0.05
		done
		SAW="$SAW (in $(( ($(date +%s%N) - Began) / 1000000 )) ms)"
		return 1
	}
	# (what was seen, said when it fails: the red of x 3 each tenth of a
	# second, the background's and a window's, and which grim)
	slid_wrong() {
		fail "$1 (background $BG, window $WIN; seen:$SAW; grim $(grim -h 2>&1 | head -1); $(msg layers | tr '\n' ' '))"
	}
	sleep 0.5
	BG=$(red 3 300)             # (the gap, left of the windows: the background)
	WIN=$(red 1260 300)         # (the right-hand window)
	near "$BG" "$WIN" && fail "a window and the background tell apart ($BG, $WIN)"
	# (x 3, in the gap left of the windows: the background at rest; while
	# they slide, a window passes over it, going off to the left and coming
	# back in from there)
	msg animations 3000 >/dev/null
	msg workspace 10 >/dev/null
	passed_over || slid_wrong "workspace 10: the windows slide off, not gone at once"
	sleep 3.3
	near "$(red 3 300)" "$BG" || fail "workspace 10: the background once they've slid ($(red 3 300))"
	near "$(red 1260 300)" "$BG" || fail "workspace 10: the windows gone once they've slid ($(red 1260 300))"
	msg workspace 1 >/dev/null
	passed_over || slid_wrong "back to 1: the windows slide in from the left, not there at once"
	sleep 3.3
	near "$(red 3 300)" "$BG" || fail "back to 1: the gap, once they've slid ($(red 3 300))"
	near "$(red 1260 300)" "$WIN" || fail "back to 1: the windows there once they've slid ($(red 1260 300), not $WIN)"
	msg animations 0 >/dev/null
	echo "ok   workspaces slide: off to the left, in from the left going back"
	msg opacity 1 >/dev/null
	sleep 0.3
	SOLID=$(red 1260 300)
	msg opacity 0.3 >/dev/null
	sleep 0.3
	SEE=$(red 1260 300)
	near "$SOLID" "$SEE" && fail "opacity 0.3: the background shows through ($SOLID, $SEE)"
	msg opacity 0.96 >/dev/null
	msg opacity unfocused 0.92 >/dev/null
	case $(msg opacity 7) in "opacity 0.2 to 1"*) ;; *) fail "opacity 7 is answered" ;; esac
	msg animations 160 >/dev/null
	echo "ok   opacity: windows see-through ($SOLID solid, $SEE at 0.3)"
else
	echo "(no grim: workspaces sliding and opacity not seen)"
fi

[ -z "$(msg keyboard us - -)" ] || fail "keyboard us is taken"
case $(msg keyboard nosuchlayout - -) in "no such keyboard layout"*) ;; *) fail "a layout that isn't there is said, and not taken" ;; esac
msg keyboard us >/dev/null
echo "ok   keyboard: a layout, and one that isn't there"

# the mouse's settings, and the cursor's (no mouse here: as they're said)
msg mouse | grep -q "^cursor_size 24$" || fail "mouse: the cursor's size as it is: $(msg mouse)"
msg mouse natural_scrolling yes >/dev/null
msg mouse speed -0.5 >/dev/null
msg mouse cursor_size 48 >/dev/null
msg mouse | grep -q "^natural_scrolling yes$" && msg mouse | grep -q "^speed -0.5$" && msg mouse | grep -q "^cursor_size 48$" || fail "mouse: the settings changed: $(msg mouse)"
case $(msg mouse speed 3) in "mouse speed"*) ;; *) fail "a speed too fast is answered" ;; esac
case $(msg mouse cursor_size 2) in "mouse cursor_size"*) ;; *) fail "a cursor too small is answered" ;; esac
echo "ok   mouse: its settings, and the cursor's size"

SCREEN=$(msg screens | cut -d' ' -f1)
msg output "$SCREEN" 100 50 >/dev/null
msg screens | grep -q "^$SCREEN 100 50 " || fail "output: $(msg screens)"
msg output "$SCREEN" 0 0 >/dev/null
echo "ok   output: a screen placed"

msg corners 4 >/dev/null
wait_until "style?" '^cabby 4 30$'
msg style minimal >/dev/null
wait_until "style?" '^minimal 0 0$'
shot minimal-style
case $(msg style fancy) in "style minimal|cabby"*) ;; *) fail "style fancy is answered" ;; esac
echo "ok   style minimal: square, no headers"

msg unbind all >/dev/null
[ -z "$(msg keys)" ] || fail "unbind all: $(msg keys | head -2)"
echo "ok   unbind all"

# --new-config: the minimal one written, the Cabby one kept
"$CABPATCH" --new-config minimal >/dev/null || fail "--new-config minimal"
grep -q 'cabpatch.style "minimal"' "$CONFIG/config.cby" || fail "--new-config minimal writes it"
grep -q 'cabpatch.style "cabby"' "$CONFIG/config.cby.old" || fail "--new-config keeps the old one"
cp config/cabpatch.cby "$CONFIG/" 2>/dev/null || true
cabby --check "$CONFIG/config.cby" || fail "the minimal config checks"
echo "ok   --new-config minimal (the Cabby one kept as config.cby.old)"

msg exit >/dev/null || true
wait "$PID" 2>/dev/null || true

# a login screen's other style (config.cby is minimal now): the Cabby
# style's own config, written beside it the first time, and run; the
# minimal one left as it is
${WRAP:-} "$CABPATCH" --style cabby >"$LOG" 2>&1 &
PID=$!
n=0
until msg version >/dev/null 2>&1; do
	kill -0 "$PID" 2>/dev/null || fail "cabpatch --style cabby, with a minimal config.cby, stopped as it started"
	[ "$n" -lt 50 ] || fail "cabpatch's socket never came (--style cabby, the second time)"
	sleep 0.1
	n=$((n + 1))
done
grep -q 'cabpatch.style "cabby"' "$CONFIG/config-cabby.cby" || fail "--style cabby with a minimal config.cby: config-cabby.cby written"
grep -q 'cabpatch.style "minimal"' "$CONFIG/config.cby" || fail "config.cby left as it was"
wait_until "style?" '^cabby '
echo "ok   --style cabby with a minimal config.cby: config-cabby.cby, written and run"
msg exit >/dev/null || true
echo "all passed"
