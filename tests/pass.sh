#!/bin/sh
# msg pass_next: the next key goes to the window, not to what it's bound to
# (Cabsettings, waiting for new keys for something). Alt+b bound to make a
# file: typed (wtype), the file's made; after pass_next, it isn't; and after
# that one key, it is again.
#
#   tests/pass.sh ./cabpatch
set -eu
command -v wtype >/dev/null || { echo "skip pass_next (no wtype to type with)"; exit 0; }

. "$(dirname "$0")/lib.sh"

# a keyboard there all along (each wtype is a keyboard only while it types)
wtype -s 120000 -k Shift_L &
KEEPER=$!
sleep 0.5
Made=$XDG_RUNTIME_DIR/made
msg bind Alt+b spawn touch "$Made" >/dev/null
made_in_a_while() {
	n=0
	until [ -f "$Made" ]; do
		[ "$n" -lt 20 ] || return 1
		sleep 0.1
		n=$((n + 1))
	done
}
wtype -M alt b -m alt
made_in_a_while || fail "Alt+b, bound: its command run"
rm -f "$Made"
echo "ok   a key bound: its command run"
msg pass_next >/dev/null
wtype -M alt b -m alt
! made_in_a_while || fail "after pass_next, Alt+b went to its binding"
echo "ok   after pass_next: the key not taken by its binding"
wtype -M alt b -m alt
made_in_a_while || fail "the key after: bound again"
echo "ok   and only that key: the one after is bound again"
kill "$KEEPER" 2>/dev/null || true
