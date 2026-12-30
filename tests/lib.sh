# lib.sh -- what the tests share: Cabpatch started with no screen
# (wlroots' headless backend, drawing with pixman), with SCREENS pretend
# screens (1 if not set), and ways to ask it things and wait for them.
#
#   . tests/lib.sh ./cabpatch

CABPATCH=${1:-./cabpatch}
case $CABPATCH in /*) ;; *) CABPATCH=$PWD/$CABPATCH ;; esac
command -v foot >/dev/null || { echo "tests: needs foot (the terminal) to open windows"; exit 1; }
command -v cabby >/dev/null || { echo "tests: needs cabby, to run the settings"; exit 1; }

XDG_RUNTIME_DIR=$(mktemp -d)
chmod 700 "$XDG_RUNTIME_DIR"
LOG=$XDG_RUNTIME_DIR/cabpatch.log
export XDG_RUNTIME_DIR
# settings of the test's own (a first start writes config.cby there)
export XDG_CONFIG_HOME=$XDG_RUNTIME_DIR/config
CONFIG=$XDG_CONFIG_HOME/cabpatch
export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_HEADLESS_OUTPUTS=${SCREENS:-1} WLR_LIBINPUT_NO_DEVICES=1
export LANG=C.UTF-8
# (this computer's cursor and desktop not taken in: a big cursor of yours,
# XCURSOR_SIZE, made "the cursor's size as it is" yours, not 24)
unset XCURSOR_SIZE XCURSOR_THEME XDG_CURRENT_DESKTOP SWAYSOCK
# (its log where the test can read it, not in a file of its own)
export CABPATCH_LOG=-
# a home of its own, so a first config.cby isn't made from this computer's
# Sway settings, and what a first config starts that may be installed here
# (cabbar, and its wallpaper; the portal; the default programs set with
# xdg-mime, and GNOME's settings) does nothing: a test sees only what it
# starts itself, on any computer, not only in CI
export HOME=$XDG_RUNTIME_DIR/home
mkdir -p "$HOME" "$XDG_RUNTIME_DIR/bin"
for Program in cabbar cabpatch-portal xdg-mime gsettings; do
	printf '#!/bin/sh\nexit 0\n' >"$XDG_RUNTIME_DIR/bin/$Program"
	chmod +x "$XDG_RUNTIME_DIR/bin/$Program"
done
export PATH=$XDG_RUNTIME_DIR/bin:$PATH
# (GTK programs, as Waybar: no portals or gvfs, which mount things here
# that can't then be taken away)
export GTK_USE_PORTAL=0 GDK_DEBUG=no-portals GIO_USE_VFS=local
# (accessibility on: the environment only; the desktop's own screen reader and settings left alone)
export CABPATCH_ACCESSIBILITY_TEST=1
# (and no D-Bus session but a test's own: accessibility on takes
# org.freedesktop.a11y.Manager on the bus, which mustn't be this desktop's)
[ -n "${CABPATCH_A11Y_BUS:-}" ] || unset DBUS_SESSION_BUS_ADDRESS
unset WAYLAND_DISPLAY DISPLAY CABPATCH_SOCKET XDG_CURRENT_DESKTOP XDG_SESSION_DESKTOP SWAYSOCK

FAILED=0
PID=
finish() {
	[ -n "$PID" ] && kill "$PID" 2>/dev/null || true
	if [ "$FAILED" != 0 ]; then
		echo "--- cabpatch's log"
		cat "$LOG" 2>/dev/null || true
	fi
	for Mount in "$XDG_RUNTIME_DIR/doc" "$XDG_RUNTIME_DIR/gvfs"; do
		[ -d "$Mount" ] && { fusermount -u "$Mount" 2>/dev/null || fusermount3 -u "$Mount" 2>/dev/null || true; }
	done
	rm -rf "$XDG_RUNTIME_DIR" 2>/dev/null || true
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

# (STYLE: the first config's, minimal if not set)
# (WRAP: a program to run it in, as valgrind)
${WRAP:-} "$CABPATCH" --style "${STYLE:-minimal}" >"$LOG" 2>&1 &
PID=$!
# the first display in a new runtime directory
export WAYLAND_DISPLAY=wayland-0
n=0
until msg version >/dev/null 2>&1; do
	kill -0 "$PID" 2>/dev/null || fail "cabpatch stopped as it started"
	[ "$n" -lt "${STARTING:-50}" ] || fail "cabpatch's socket never came"
	sleep 0.1
	n=$((n + 1))
done

# until a command's answer has a line matching a pattern (5 seconds at most)
wait_until() {
	what=$1
	shift
	n=0
	until "$CABPATCH" msg "$what" 2>/dev/null | grep -q "$@"; do
		[ "$n" -lt 50 ] || fail "waited for '$*' in $what: $("$CABPATCH" msg "$what" 2>/dev/null || echo '(no answer)')"
		sleep 0.1
		n=$((n + 1))
	done
}
