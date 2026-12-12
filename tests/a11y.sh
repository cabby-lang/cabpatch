#!/bin/sh
# A screen reader's keys: Cabpatch as org.freedesktop.a11y.Manager while
# accessibility's on, on a D-Bus session of the test's own. A stand-in
# for Orca (a11y_reader.cby) watches the keyboard and grabs x; keys typed
# with wtype (a program's keyboard: zwp_virtual_keyboard_v1) go to it,
# and x to it alone, not to the window.
#
#   tests/a11y.sh ./cabpatch
set -eu

# (a bus of its own, not this desktop's: run again inside one)
if [ -z "${CABPATCH_A11Y_BUS:-}" ]; then
	command -v dbus-run-session >/dev/null || { echo "skip a screen reader's keys (no dbus-run-session)"; exit 0; }
	CABPATCH_A11Y_BUS=1 exec dbus-run-session -- "$0" "$@"
fi
command -v wtype >/dev/null || { echo "skip a screen reader's keys (no wtype to type with)"; exit 0; }

export CABPATCH_A11Y_DEBUG=1
. "$(dirname "$0")/lib.sh"
HERE=$(cd "$(dirname "$0")" && pwd)

# a window that keeps a line typed into it
printf '#!/bin/sh\nread Line\necho "$Line" >"%s/typed"\n' "$XDG_RUNTIME_DIR" >"$XDG_RUNTIME_DIR/read-a-line"
chmod +x "$XDG_RUNTIME_DIR/read-a-line"

# a keyboard there all along (as there'd be a real one): a window has the
# keys only if there's a keyboard when it's given them, and each wtype is
# a keyboard only while it types
wtype -s 120000 -k Shift_L &
KEEPER=$!
sleep 0.5

# a program's keyboard: wtype types into the window with the keys
msg spawn foot --app-id typed "$XDG_RUNTIME_DIR/read-a-line" >/dev/null
wait_for 1
wait_until windows '^typed .*focused'
sleep 0.5
wtype one
wtype -k Return
n=0
until [ -s "$XDG_RUNTIME_DIR/typed" ]; do
	[ "$n" -lt 50 ] || fail "wtype typed into the window: nothing came"
	sleep 0.1
	n=$((n + 1))
done
[ "$(cat "$XDG_RUNTIME_DIR/typed")" = one ] || fail "wtype typed 'one': $(cat "$XDG_RUNTIME_DIR/typed")"
rm "$XDG_RUNTIME_DIR/typed"
wait_for 0
echo "ok   a program's keyboard (wtype) types into the window"

# accessibility on: Cabpatch is org.freedesktop.a11y.Manager
msg accessibility on >/dev/null
n=0
until grep -q 'org.freedesktop.a11y.Manager, for the screen reader' "$LOG"; do
	[ "$n" -lt 50 ] || fail "accessibility on: org.freedesktop.a11y.Manager taken"
	sleep 0.1
	n=$((n + 1))
done
echo "ok   accessibility on: Cabpatch is org.freedesktop.a11y.Manager"

# the stand-in screen reader: told of keys, x its own
cabby "$HERE/a11y_reader.cby" >"$XDG_RUNTIME_DIR/reader.log" 2>&1 &
READER=$!
n=0
until grep -q ready "$XDG_RUNTIME_DIR/reader.log" 2>/dev/null; do
	kill -0 "$READER" 2>/dev/null || fail "the stand-in reader stopped: $(cat "$XDG_RUNTIME_DIR/reader.log")"
	[ "$n" -lt 100 ] || fail "the stand-in reader never asked for keys: $(cat "$XDG_RUNTIME_DIR/reader.log")"
	sleep 0.1
	n=$((n + 1))
done
[ "$(msg accessibility?)" = "on 1 told of keys" ] || fail "accessibility?, with a reader: $(msg accessibility?)"
echo "ok   a screen reader asks for keys (accessibility?: $(msg accessibility?))"

msg spawn foot --app-id typed "$XDG_RUNTIME_DIR/read-a-line" >/dev/null
wait_for 1
wait_until windows '^typed .*focused'
sleep 0.5
wtype axb
wtype -k Return
n=0
until [ -s "$XDG_RUNTIME_DIR/typed" ]; do
	[ "$n" -lt 50 ] || fail "typed with a reader watching: nothing came (the reader heard: $(cat "$XDG_RUNTIME_DIR/reader.log"); windows: $(msg windows))"
	sleep 0.1
	n=$((n + 1))
done
sleep 0.3
# (keysyms: a 97, x 120, b 98; unichar the same; keycodes xkbcommon's)
grep -q '^press 97 97 ' "$XDG_RUNTIME_DIR/reader.log" || fail "the reader told of a: $(cat "$XDG_RUNTIME_DIR/reader.log")"
grep -q '^release 97 ' "$XDG_RUNTIME_DIR/reader.log" || fail "the reader told of a's release: $(cat "$XDG_RUNTIME_DIR/reader.log")"
grep -q '^press 120 120 ' "$XDG_RUNTIME_DIR/reader.log" || fail "the reader told of x: $(cat "$XDG_RUNTIME_DIR/reader.log")"
[ "$(cat "$XDG_RUNTIME_DIR/typed")" = ab ] || fail "x grabbed by the reader, kept from the window (ab): $(cat "$XDG_RUNTIME_DIR/typed")"
rm "$XDG_RUNTIME_DIR/typed"
wait_for 0
echo "ok   the reader's told of keys, and x (grabbed) is its alone: the window has ab"

# the reader gone: forgotten, and x is the window's again
kill "$READER"
n=0
until [ "$(msg accessibility?)" = on ]; do
	[ "$n" -lt 50 ] || fail "the reader gone, forgotten: $(msg accessibility?)"
	sleep 0.1
	n=$((n + 1))
done
msg spawn foot --app-id typed "$XDG_RUNTIME_DIR/read-a-line" >/dev/null
wait_for 1
wait_until windows '^typed .*focused'
sleep 0.5
wtype axb
wtype -k Return
n=0
until [ -s "$XDG_RUNTIME_DIR/typed" ]; do
	[ "$n" -lt 50 ] || fail "typed with the reader gone: nothing came"
	sleep 0.1
	n=$((n + 1))
done
[ "$(cat "$XDG_RUNTIME_DIR/typed")" = axb ] || fail "the reader gone, x the window's again (axb): $(cat "$XDG_RUNTIME_DIR/typed")"
wait_for 0
echo "ok   the reader gone: forgotten, and every key the window's"

msg accessibility off >/dev/null
[ "$(msg accessibility?)" = off ] || fail "accessibility off"
kill "$KEEPER" 2>/dev/null || true
msg exit >/dev/null 2>&1 || true
echo "all passed"
