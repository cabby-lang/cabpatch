#!/bin/sh
# focus_follows_mouse: the keys go to the window the pointer moves into;
# not while it stays in one (a new window keeps them), nor when it's off.
#
#   tests/focus_mouse.sh ./cabpatch
set -eu

. "$(dirname "$0")/lib.sh"

msg spawn foot --app-id left >/dev/null
wait_for 1
msg spawn foot --app-id right >/dev/null
wait_for 2
# the newest is the master, on the left: "right" there, "left" on the stack
middle() {
	msg windows | grep "^$1 " | { read -r _ _ X Y W H _; echo "$((X + W / 2)) $((Y + H / 2))"; }
}
focused() {
	msg windows | grep ' focused' | cut -d' ' -f1
}
At=$(middle left)
msg pointer $At >/dev/null
[ "$(focused)" = left ] || fail "pointer into 'left': focused $(focused)"
echo "ok   the pointer into a window gives it the keys"
At=$(middle right)
msg pointer $At >/dev/null
[ "$(focused)" = right ] || fail "pointer into 'right': focused $(focused)"
echo "ok   and into another"
msg focus left >/dev/null 2>&1 || msg "focus toggle" >/dev/null
Was=$(focused)
msg pointer $(echo "$At" | { read -r X Y; echo "$((X + 5)) $Y"; }) >/dev/null
[ "$(focused)" = "$Was" ] || fail "moved within a window: the keys went from $Was to $(focused)"
echo "ok   moving within the window doesn't take them back"
msg focus_follows_mouse off >/dev/null
At=$(middle left)
msg pointer $At >/dev/null
At=$(middle right)
msg pointer $At >/dev/null
[ "$(focused)" = "$Was" ] || fail "off: the keys went to $(focused)"
echo "ok   off: they stay"
echo "all passed"
