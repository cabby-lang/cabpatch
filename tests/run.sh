#!/bin/sh
# Cabpatch started with no screen (wlroots' headless backend, drawing with
# pixman), two foot terminals opened in it, and what it does with them
# checked through `cabpatch msg`.
#
#   tests/run.sh ./cabpatch
set -eu

CABPATCH=${1:-./cabpatch}
case $CABPATCH in /*) ;; *) CABPATCH=$PWD/$CABPATCH ;; esac
command -v foot >/dev/null || { echo "run.sh: needs foot (the terminal) to open windows"; exit 1; }
command -v cabby >/dev/null || { echo "run.sh: needs cabby, to run the settings"; exit 1; }

XDG_RUNTIME_DIR=$(mktemp -d)
chmod 700 "$XDG_RUNTIME_DIR"
LOG=$XDG_RUNTIME_DIR/cabpatch.log
export XDG_RUNTIME_DIR
# settings of the test's own (a first start writes config.cby there)
export XDG_CONFIG_HOME=$XDG_RUNTIME_DIR/config
CONFIG=$XDG_CONFIG_HOME/cabpatch
export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_HEADLESS_OUTPUTS=1 WLR_LIBINPUT_NO_DEVICES=1
export LANG=C.UTF-8
unset WAYLAND_DISPLAY DISPLAY CABPATCH_SOCKET

FAILED=0
PID=
finish() {
	[ -n "$PID" ] && kill "$PID" 2>/dev/null || true
	if [ "$FAILED" != 0 ]; then
		echo "--- cabpatch's log"
		cat "$LOG" 2>/dev/null || true
	fi
	rm -rf "$XDG_RUNTIME_DIR"
}
trap finish EXIT

fail() {
	echo "FAIL: $*"
	FAILED=1
	exit 1
}

msg() { "$CABPATCH" msg "$@"; }

# until a command's answer has this many lines (5 seconds at most)
lines_of() { printf '%s' "$1" | grep -c . || true; }
wait_for() {
	n=0
	while [ "$n" -lt 50 ]; do
		[ "$(lines_of "$(msg windows 2>/dev/null || true)")" = "$1" ] && return 0
		sleep 0.1
		n=$((n + 1))
	done
	fail "waited for $1 windows; there are: $(msg windows 2>/dev/null || echo '(no answer)')"
}

"$CABPATCH" >"$LOG" 2>&1 &
PID=$!
# the first display in a new runtime directory
export WAYLAND_DISPLAY=wayland-0
n=0
until msg version >/dev/null 2>&1; do
	kill -0 "$PID" 2>/dev/null || fail "cabpatch stopped as it started"
	[ "$n" -lt 50 ] || fail "cabpatch's socket never came"
	sleep 0.1
	n=$((n + 1))
done
echo "ok   $(msg version)"

[ "$(msg workspaces)" = 1 ] || fail "starts on workspace 1, not $(msg workspaces)"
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
[ "$(msg workspaces)" = 2 ] || fail "workspace 2: $(msg workspaces)"
msg windows | grep -q '^one 2 .* focused' || fail "workspace 2 focuses its window: $(msg windows)"
echo "ok   workspace 2"

msg fullscreen >/dev/null
msg windows | grep -q '^one 2 .*fullscreen' || fail "fullscreen: $(msg windows)"
msg fullscreen >/dev/null
echo "ok   fullscreen"

msg close >/dev/null
wait_for 1
echo "ok   close"

case $(msg nonsense) in "no such command"*) ;; *) fail "an unknown command is answered" ;; esac
case $(msg gap wide) in pixels*) ;; *) fail "gap wide is answered" ;; esac
case $(msg color focused red) in "color background"*) ;; *) fail "color focused red is answered" ;; esac
case $(msg ratio lots) in "a share"*) ;; *) fail "ratio lots is answered" ;; esac
echo "ok   unknown commands, and wrong settings"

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
	msg spawn fuzzel >/dev/null
	n=0
	until msg layers | grep -q '^launcher .* keyboard$'; do
		[ "$n" -lt 100 ] || fail "fuzzel with the keyboard: $(msg layers)"
		sleep 0.1
		n=$((n + 1))
	done
	echo "ok   fuzzel: a launcher, with the keyboard"
	pkill -x fuzzel
	n=0
	while msg layers | grep -q '^launcher'; do
		[ "$n" -lt 50 ] || fail "fuzzel gone: $(msg layers)"
		sleep 0.1
		n=$((n + 1))
	done
	msg windows | grep -q '^two 1 .* focused' || fail "the window has the focus back: $(msg windows)"
	echo "ok   fuzzel gone, the window focused"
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
