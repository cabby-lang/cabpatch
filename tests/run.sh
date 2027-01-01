#!/bin/sh
# Cabpatch started with no screen (wlroots' headless backend, drawing with
# pixman), two foot terminals opened in it, and what it does with them
# checked through `cabpatch msg`.
#
#   tests/run.sh ./cabpatch
set -eu

. "$(dirname "$0")/lib.sh"

echo "ok   $(msg version)"
# (master and stack: the new window on the left; tests/smart.sh has the smart layout)
msg layout master >/dev/null

msg workspaces | grep -q '^1 HEADLESS-1 focused 0$' || fail "starts on workspace 1: $(msg workspaces)"
echo "ok   starts on workspace 1"

msg spawn foot --app-id one >/dev/null
wait_for 1
set -- $(msg windows)
[ "$1 $2" = "one 1" ] || fail "one window, on workspace 1: $*"
[ "${7:-}" = focused ] || fail "the new window has the focus: $*"
WIDE=$5
echo "ok   one window, the whole screen ($3 $4 $5 $6)"

msg spawn foot --app-id two >/dev/null
wait_for 2
TWO=$(msg windows)
FIRST=$(printf '%s\n' "$TWO" | sed -n 1p)
SECOND=$(printf '%s\n' "$TWO" | sed -n 2p)
set -- $FIRST
[ "$1" = two ] && [ "${7:-}" = focused ] || fail "the new window is the master, with the focus: $FIRST"
MX=$3
MW=$5
set -- $SECOND
[ "$1" = one ] || fail "the old window is in the stack: $SECOND"
[ "$3" -gt "$MX" ] || fail "the stack is right of the master: $TWO"
[ "$MW" -lt "$WIDE" ] && [ "$5" -lt "$WIDE" ] || fail "the two share the screen: $TWO"
echo "ok   two windows side by side (master $MW wide, stack $5)"

msg focus next >/dev/null
msg windows | grep -q '^one .* focused' || fail "focus next: $(msg windows)"
echo "ok   focus next"

msg swap next >/dev/null
[ "$(msg windows | sed -n 1p | cut -d' ' -f1)" = one ] || fail "swap: $(msg windows)"
echo "ok   swap"

msg ratio +0.1 >/dev/null
set -- $(msg windows | sed -n 1p)
[ "$5" -gt "$MW" ] || fail "ratio +0.1 widens the master: $MW, then $5"
echo "ok   ratio"

msg move 2 >/dev/null
msg windows | grep -q '^one 2 ' || fail "move 2: $(msg windows)"
set -- $(msg windows | grep '^two ')
[ "$5" = "$WIDE" ] || fail "the one left on workspace 1 fills it: $*"
echo "ok   move to workspace 2"

msg workspace 2 >/dev/null
msg workspaces | grep -q '^2 HEADLESS-1 focused 1$' || fail "workspace 2: $(msg workspaces)"
msg windows | grep -q '^one 2 .* focused' || fail "workspace 2 focuses its window: $(msg windows)"
echo "ok   workspace 2"

msg fullscreen >/dev/null
msg windows | grep -q '^one 2 .*fullscreen' || fail "fullscreen: $(msg windows)"
echo "ok   fullscreen"

# a window opened behind a fullscreen one (a program's tests, popping up
# and going): the fullscreen one stays in front, and keeps the keys
msg spawn foot --app-id popup >/dev/null
wait_for 3
msg windows | grep -q '^one 2 .* focused' || fail "a window opened behind a fullscreen one: it keeps the keys: $(msg windows)"
msg windows | grep -q '^popup 2 .* focused' && fail "the one opened behind it hasn't the keys: $(msg windows)"
pkill -f "app-id popup"
wait_for 2
msg windows | grep -q '^one 2 .* focused' || fail "that one gone: the fullscreen one has the keys still: $(msg windows)"
msg fullscreen >/dev/null
echo "ok   a window opened behind a fullscreen one: the keys stay with it"

msg close >/dev/null
wait_for 1
echo "ok   close"

msg rule three borderless float >/dev/null
msg rules | grep -q '^three borderless float$' || fail "rules: $(msg rules)"
msg spawn foot --app-id three >/dev/null
wait_for 2
msg windows | grep -q '^three .* floating borderless' || fail "a rule's window: $(msg windows)"
case $(msg rule three sideways) in "rule APP"*) ;; *) fail "rule three sideways is answered" ;; esac
msg close >/dev/null
wait_for 1
echo "ok   rules: three opens floating, with no border"

# a rule's workspace (two still open on 1): four opens on 4, the workspace shown staying shown (and the
# keys where they were); five, following, takes you to 6
msg rule four workspace 4 >/dev/null
msg rule five workspace 6 follow >/dev/null
msg rules | grep -q '^four workspace 4$' || fail "rules, a workspace: $(msg rules)"
case $(msg rule four workspace 11) in "rule APP"*) ;; *) fail "rule four workspace 11 is answered" ;; esac
# rules for the same program add up (as a config's borderless, then its workspace)
msg rule five borderless >/dev/null
msg rules | grep -q '^five borderless workspace 6 follow$' || fail "rules add up: $(msg rules)"
msg rule five border >/dev/null
msg rules | grep -q '^five workspace 6 follow$' || fail "border undoes borderless, the rest kept: $(msg rules)"
# headerless on its own (a title, no border; no title, a border)
msg rule six headerless >/dev/null
msg rule seven borderless >/dev/null
msg rules | grep -q '^six headerless$' || fail "headerless, on its own: $(msg rules)"
msg rules | grep -q '^seven borderless$' || fail "borderless, on its own: $(msg rules)"
msg rule six header >/dev/null
msg rules | grep -q '^six$' || fail "header undoes headerless: $(msg rules)"
msg rule four workspace 4 >/dev/null
Before=$(msg workspaces | awk '$3 == "focused" { print $1 }')
msg spawn foot --app-id four >/dev/null
wait_for 2
msg windows | grep -q '^four 4 ' || fail "a rule's workspace: four on 4: $(msg windows)"
msg windows | grep -q '^four .*focused' && fail "four, on a workspace not shown, not given the keys: $(msg windows)"
msg workspaces | grep -q "^$Before .* focused" || fail "workspace $Before still shown, four opening on 4: $(msg workspaces)"
msg spawn foot --app-id five >/dev/null
wait_for 3
msg windows | grep -q '^five 6 .*focused' || fail "five, following, on 6 with the keys: $(msg windows)"
msg workspaces | grep -q '^6 .* focused' || fail "five, following: workspace 6 shown: $(msg workspaces)"
msg close >/dev/null
wait_for 2
msg workspace 4 >/dev/null
msg close >/dev/null
wait_for 1
msg workspace "$Before" >/dev/null
echo "ok   rules: four opens on workspace 4 (the one shown staying shown), five on 6 (followed)"

case $(msg nonsense) in "no such command"*) ;; *) fail "an unknown command is answered" ;; esac
case $(msg gap wide) in pixels*) ;; *) fail "gap wide is answered" ;; esac
case $(msg color focused red) in "color background"*) ;; *) fail "color focused red is answered" ;; esac
case $(msg ratio lots) in "a share"*) ;; *) fail "ratio lots is answered" ;; esac
case $(msg animations soon) in milliseconds*) ;; *) fail "animations soon is answered" ;; esac
[ -z "$(msg animations 200)" ] || fail "animations 200 is taken"
echo "ok   unknown commands, and wrong settings"

# keyboard layouts: Cabby's own (data/xkb, beside it), which is typed with,
# another chosen, and how a held key repeats
[ -z "$(msg keyboard us,cabby ,greek grp:ctrl_space_toggle)" ] || fail "Cabby's Greek keyboard taken: $(msg keyboard us,cabby ,greek grp:ctrl_space_toggle)"
[ "$(msg keyboard? | head -2 | tr '\n' ';')" = "us active;cabby(greek);" ] || fail "keyboard?: $(msg keyboard?)"
msg keyboard next >/dev/null
[ "$(msg keyboard? | head -2 | tr '\n' ';')" = "us;cabby(greek) active;" ] || fail "keyboard next: $(msg keyboard?)"
for V in latin german oldenglish; do
	[ -z "$(msg keyboard cabby $V -)" ] || fail "Cabby's $V keyboard: $(msg keyboard cabby $V -)"
done
case $(msg keyboard cabby klingon -) in "no such keyboard layout"*) ;; *) fail "a keyboard that isn't there is answered" ;; esac
msg keyboard? | grep -q "^cabby(oldenglish) active$" || fail "the one before kept: $(msg keyboard?)"
[ -z "$(msg repeat 400 30)" ] && msg keyboard? | grep -q "^repeat 400 30$" || fail "repeat 400 30: $(msg keyboard?)"
case $(msg repeat 5 5) in "repeat DELAY"*) ;; *) fail "repeat 5 5 is answered" ;; esac
msg keyboard us - - >/dev/null
echo "ok   keyboards: Cabby's Greek, Latin, German and Old English; another typed with; repeating"

# accessibility: programs started after it asked to be readable; off again
case $(msg accessibility loudly) in "accessibility on|off"*) ;; *) fail "accessibility loudly is answered" ;; esac
[ "$(msg accessibility?)" = off ] || fail "accessibility off at first"
[ -z "$(msg accessibility on)" ] || fail "accessibility on is taken"
[ "$(msg accessibility?)" = on ] || fail "accessibility on, asked: $(msg accessibility?)"
msg spawn "echo \"\$QT_ACCESSIBILITY \$ACCESSIBILITY_ENABLED\" >\"$XDG_RUNTIME_DIR/a11y\"" >/dev/null
n=0
until [ -s "$XDG_RUNTIME_DIR/a11y" ]; do
	[ "$n" -lt 50 ] || fail "a program started with accessibility on: nothing written"
	sleep 0.1
	n=$((n + 1))
done
[ "$(cat "$XDG_RUNTIME_DIR/a11y")" = "1 1" ] || fail "a program started with accessibility on is asked to be readable: $(cat "$XDG_RUNTIME_DIR/a11y")"
msg accessibility off >/dev/null
[ "$(msg accessibility?)" = off ] || fail "accessibility off again"
echo "ok   accessibility on: programs asked to be readable; and off"

[ -f "$CONFIG/config.cby" ] || fail "a first start writes config.cby"
[ -f "$CONFIG/cabpatch.cby" ] || fail "cabpatch.cby is written beside it"
cabby --check "$CONFIG/config.cby" || fail "the config.cby written checks"
echo "ok   config.cby and cabpatch.cby written"

cat >"$CONFIG/config.cby" <<'CONFIG'
use local cabpatch

int main {
	cabpatch.gap 0
	cabpatch.bind "Super+b", "spawn foot --app-id three"
	cabpatch.unbind "Super+space"
	cabpatch.color "focused", "#ff000080"
	cabpatch.ratio 0.5
	println "the config ran, on workspace", cabpatch.current_workspace
	return 0
}
CONFIG
msg workspace 1 >/dev/null
msg reload >/dev/null
n=0
until msg keys | grep -q '^Super+b spawn foot --app-id three$'; do
	[ "$n" -lt 100 ] || fail "reload runs the config: $(msg keys)"
	sleep 0.1
	n=$((n + 1))
done
! msg keys | grep -q '^Super+space ' || fail "the config unbinds Super+space"
msg keys | grep -q '^Super+Return spawn' || fail "reload keeps the usual keys"
n=0
until msg windows | grep -q '^two 1 0 0 '; do
	[ "$n" -lt 50 ] || fail "gap 0: $(msg windows)"
	sleep 0.1
	n=$((n + 1))
done
grep -q "the config ran, on workspace 1" "$LOG" || sleep 1
grep -q "the config ran, on workspace 1" "$LOG" || fail "the config talks to Cabpatch"
echo "ok   reload runs config.cby (keys, gap, colors)"

# layer-shell: a bar takes room at the top, and the windows tile below it
if command -v waybar >/dev/null; then
	mkdir -p "$XDG_RUNTIME_DIR/waybar"
	cat >"$XDG_RUNTIME_DIR/waybar/config" <<'BAR'
{ "layer": "top", "position": "top", "height": 30, "modules-left": ["clock"], "modules-center": [], "modules-right": [] }
BAR
	: >"$XDG_RUNTIME_DIR/waybar/style.css"
	SESSION=
	command -v dbus-run-session >/dev/null && SESSION="dbus-run-session --"
	NO_AT_BRIDGE=1 GTK_A11Y=none $SESSION waybar -c "$XDG_RUNTIME_DIR/waybar/config" -s "$XDG_RUNTIME_DIR/waybar/style.css" >"$XDG_RUNTIME_DIR/waybar.log" 2>&1 &
	BAR=$!
	n=0
	until msg layers | grep -q '^waybar top 0 0 [0-9]* 30$'; do
		[ "$n" -lt 100 ] || { cat "$XDG_RUNTIME_DIR/waybar.log"; fail "Waybar on top: $(msg layers)"; }
		sleep 0.1
		n=$((n + 1))
	done
	n=0
	until msg windows | grep -q '^two 1 0 30 '; do
		[ "$n" -lt 50 ] || fail "the window below the bar: $(msg windows)"
		sleep 0.1
		n=$((n + 1))
	done
	echo "ok   Waybar: a bar at the top, windows below it"
	msg fullscreen >/dev/null
	msg windows | grep -q '^two 1 0 0 .*fullscreen' || fail "fullscreen covers the bar: $(msg windows)"
	msg fullscreen >/dev/null
	echo "ok   fullscreen over the bar"
	pkill -x waybar || kill "$BAR"
	n=0
	until msg windows | grep -q '^two 1 0 0 '; do
		[ "$n" -lt 50 ] || fail "the bar's room back: $(msg windows)"
		sleep 0.1
		n=$((n + 1))
	done
	echo "ok   the bar gone, its room back"
else
	echo "skip Waybar (not installed)"
fi

# a launcher has the keyboard while it's open
if command -v fuzzel >/dev/null; then
	msg menu_fade 0.3 >/dev/null
	msg spawn fuzzel >/dev/null
	n=0
	until msg layers | grep -q '^launcher .* keyboard$'; do
		[ "$n" -lt 100 ] || fail "fuzzel with the keyboard: $(msg layers)"
		sleep 0.1
		n=$((n + 1))
	done
	echo "ok   fuzzel: a launcher, with the keyboard"
	sleep 0.5
	[ "$(msg menu_fade | head -1)" = "0.3 0.3" ] || fail "the windows faded behind the launcher: $(msg menu_fade)"
	echo "ok   the windows faded behind it"
	pkill -x fuzzel
	n=0
	while msg layers | grep -q '^launcher'; do
		[ "$n" -lt 50 ] || fail "fuzzel gone: $(msg layers)"
		sleep 0.1
		n=$((n + 1))
	done
	msg windows | grep -q '^two 1 .* focused' || fail "the window has the focus back: $(msg windows)"
	sleep 0.5
	[ "$(msg menu_fade | head -1)" = "0.3 1.0" ] || fail "the windows solid again: $(msg menu_fade)"
	echo "ok   fuzzel gone, the window focused, and solid again"
else
	echo "skip fuzzel (not installed)"
fi

msg exit >/dev/null || true
n=0
while kill -0 "$PID" 2>/dev/null; do
	[ "$n" -lt 50 ] || fail "exit did not stop it"
	sleep 0.1
	n=$((n + 1))
done
wait "$PID" || fail "cabpatch exited with $?"
PID=
echo "ok   exit"
echo "all passed"
