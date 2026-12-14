#!/bin/sh
# spawn_once (msg once COMMAND): started unless it's running; asked
# again, not started again; once it's ended after running a while (killed:
# cabbar with pkill -9), started again (Mod+Shift+r's reload asks again).
# (One ended at once, done, isn't: tests/lock.sh.)
#
#   tests/once.sh ./cabpatch
set -eu

. "$(dirname "$0")/lib.sh"

count() {
	pgrep -fc "^sleep 3171" || true
}
msg once sleep 3171 >/dev/null
sleep 0.5
[ "$(count)" = 1 ] || fail "once: started $(count) times"
echo "ok   started"
msg once sleep 3171 >/dev/null
sleep 0.5
[ "$(count)" = 1 ] || fail "asked again while it runs: $(count) running"
echo "ok   asked again while it runs: not started again"
sleep 5
pkill -9 -f "^sleep 3171"
sleep 0.5
msg once sleep 3171 >/dev/null
sleep 0.5
[ "$(count)" = 1 ] || fail "asked again once it ended: $(count) running"
echo "ok   asked again once it was killed: started again"
pkill -f "^sleep 3171" || true
echo "all passed"
