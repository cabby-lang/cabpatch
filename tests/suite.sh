#!/bin/sh
# The Cabby programs (CabRider, Cabemu, Cabview, Cabsettings) opened in
# Cabpatch, in the minimal style and in Cabby style: each one's window
# comes, tiled. They're found on the PATH (CI builds them; skipped here
# if they aren't).
#
#   STYLE=minimal tests/suite.sh ./cabpatch
set -eu

PROGRAMS="cabrider cabemu cabview cabsettings"
Have=""
for P in $PROGRAMS; do
	command -v "$P" >/dev/null && Have="$Have $P"
done
[ -n "$Have" ] || { echo "skip suite (none of $PROGRAMS installed)"; exit 0; }

STYLE=${STYLE:-minimal}
. "$(dirname "$0")/lib.sh"
export SDL_VIDEO_DRIVER=wayland LIBGL_ALWAYS_SOFTWARE=1
# (BARE=1: a config without the rules for the Cabby programs, as one
# written before they were there)
if [ "${BARE:-}" = 1 ]; then
	sed -i '/cabpatch.rule/d' "$CONFIG/config.cby"
	msg reload >/dev/null
	sleep 2
	msg rules
fi

for P in $Have; do
	msg spawn "$P >$XDG_RUNTIME_DIR/$P.log 2>&1" >/dev/null
	n=0
	until msg windows | grep -q "^$P "; do
		if [ "$n" -ge 150 ]; then
			echo "--- windows"; msg windows
			echo "--- $P's own words"; cat "$XDG_RUNTIME_DIR/$P.log" 2>/dev/null
			echo "--- is it running?"; pgrep -a "$P" || echo "(no)"
			fail "$P, in the $STYLE style: its window never came"
		fi
		sleep 0.1
		n=$((n + 1))
	done
	set -- $(msg windows | grep "^$P ")
	echo "ok   $P's window, in the $STYLE style${BARE:+ (no rules)}: $3 $4 $5 $6"
	# (a picture of it, to see it's drawn: SHOTS)
	if [ -n "${SHOTS:-}" ] && command -v grim >/dev/null; then
		sleep 1.5
		grim "$SHOTS/suite-$STYLE${BARE:+-bare}-$P.png" 2>/dev/null || true
	fi
	msg close >/dev/null
	wait_for 0
done
echo "all passed"
