#!/bin/sh
# Cabby style's pictures (headers, corners) made and let go of again and
# again, with Cabpatch under valgrind: each header is drawn again when the
# focus moves, and the one before is given back to wlroots, which must let
# go of what it hung on it (the renderer's texture of it) before it's freed.
#
#   tests/frames.sh ./cabpatch
set -eu

command -v valgrind >/dev/null || { echo "skip frames (no valgrind)"; exit 0; }
# (Arch's valgrind wants glibc's debugging symbols, which a container hasn't)
valgrind -q true >/dev/null 2>&1 || { echo "skip frames (valgrind can't run here)"; exit 0; }
STYLE=cabby
VG_LOG=$(mktemp)
WRAP="valgrind --log-file=$VG_LOG --error-exitcode=9"
STARTING=600
. "$(dirname "$0")/lib.sh"

wait_until "style?" '^cabby 10 30$'
msg spawn foot --app-id one >/dev/null
msg spawn foot --app-id two >/dev/null
n=0
until [ "$(lines_of "$(msg windows 2>/dev/null || true)")" = 2 ]; do
	[ "$n" -lt 300 ] || fail "two windows under valgrind: $(msg windows)"
	sleep 0.1
	n=$((n + 1))
done
for i in 1 2 3 4 5 6; do
	msg focus next >/dev/null
	sleep 0.3
done
msg corners 6 >/dev/null
msg style minimal >/dev/null
msg style cabby >/dev/null
sleep 1
msg close >/dev/null
msg close >/dev/null
sleep 1
msg exit >/dev/null || true
n=0
while kill -0 "$PID" 2>/dev/null; do
	[ "$n" -lt 300 ] || fail "exit under valgrind"
	sleep 0.1
	n=$((n + 1))
done
PID=
if grep -q "Invalid \(read\|write\|free\)" "$VG_LOG"; then
	grep -A12 "Invalid \(read\|write\|free\)" "$VG_LOG" | head -60
	fail "valgrind: memory used after it was freed"
fi
echo "ok   headers and corners drawn again and again, no memory used after it's freed (valgrind)"
rm -f "$VG_LOG"
echo "all passed"
