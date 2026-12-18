#!/bin/sh
# The screen locked (swaylock, through ext-session-lock), idle told of
# (swayidle, through ext-idle-notify), programs started once, and the drag
# modifier, with no screen. A lock can't be undone here (it wants a
# password): it's checked that it holds, even when the lock program dies.
#
#   SHOTS=dir tests/lock.sh ./cabpatch
set -eu

. "$(dirname "$0")/lib.sh"
SHOTS=${SHOTS:-}

# programs started once: not again when asked again (a reload)
msg once touch "$XDG_RUNTIME_DIR/once" >/dev/null
sleep 0.5
[ -f "$XDG_RUNTIME_DIR/once" ] || fail "once: started the first time"
rm "$XDG_RUNTIME_DIR/once"
msg once touch "$XDG_RUNTIME_DIR/once" >/dev/null
sleep 0.5
[ ! -f "$XDG_RUNTIME_DIR/once" ] || fail "once: not started again"
echo "ok   once: a program started the first time only"

[ -z "$(msg drag Alt)" ] || fail "drag Alt is taken"
case $(msg drag Hyperspace) in "drag Alt"*) ;; *) fail "drag Hyperspace is answered" ;; esac
[ -z "$(msg drag none)" ] || fail "drag none is taken"
echo "ok   drag: Alt, or none, and a modifier that isn't one answered"

# idling, Cabpatch's own: nothing's touched here, so each step comes
msg idle 1 touch "$XDG_RUNTIME_DIR/idled" >/dev/null
msg idle | grep -q "^1 touch $XDG_RUNTIME_DIR/idled$" || fail "idle: its steps said: $(msg idle)"
n=0
until [ -f "$XDG_RUNTIME_DIR/idled" ]; do
	[ "$n" -lt 40 ] || fail "idle 1 COMMAND: run after a second"
	sleep 0.1
	n=$((n + 1))
done
case $(msg idle soon lock) in "idle SECONDS"*) ;; *) fail "idle with no seconds is answered" ;; esac
msg screens off >/dev/null
msg screens on >/dev/null
msg screens | grep -q . || fail "the screens off and on again: still there: $(msg screens)"
echo "ok   idle: a step done after its seconds, and the screens off and on"

# idle: nothing's touched here, so swayidle's timeout comes
if command -v swayidle >/dev/null; then
	swayidle -w timeout 1 "touch $XDG_RUNTIME_DIR/idle" >"$XDG_RUNTIME_DIR/swayidle.log" 2>&1 &
	IDLE=$!
	n=0
	until [ -f "$XDG_RUNTIME_DIR/idle" ]; do
		[ "$n" -lt 50 ] || { cat "$XDG_RUNTIME_DIR/swayidle.log"; fail "swayidle told it's idle"; }
		sleep 0.1
		n=$((n + 1))
	done
	kill "$IDLE" 2>/dev/null || true
	echo "ok   swayidle: told it's idle"
else
	echo "skip swayidle (not installed)"
fi

if ! command -v swaylock >/dev/null; then
	echo "skip swaylock (not installed)"
	echo "all passed"
	exit 0
fi
msg spawn foot --app-id one >/dev/null
wait_for 1
[ "$(msg locked?)" = unlocked ] || fail "unlocked to begin with: $(msg locked?)"
msg spawn swaylock -c 000000 >/dev/null
n=0
until [ "$(msg locked?)" = locked ]; do
	[ "$n" -lt 50 ] || fail "swaylock locks it: $(msg locked?)"
	sleep 0.1
	n=$((n + 1))
done
echo "ok   swaylock: locked"
if [ -n "$SHOTS" ] && command -v grim >/dev/null; then
	sleep 0.5
	grim "$SHOTS/locked.png" && echo "     (a picture: locked.png)"
fi

# the lock program killed: still locked, and another can take over
pkill -9 -x swaylock
sleep 0.5
[ "$(msg locked?)" = locked ] || fail "the lock program killed: still locked"
echo "ok   swaylock killed: still locked"
msg spawn swaylock -c 000000 >/dev/null
sleep 1
pgrep -x swaylock >/dev/null || fail "a second swaylock takes over the lock"
echo "ok   a new swaylock takes over"
pkill -9 -x swaylock || true

msg exit >/dev/null || true
echo "all passed"
