#!/bin/sh
# The look Cabby programs are drawn with (~/.config/cabby/look, Cabby
# 1.93's), written by Cabpatch: the Cabby style's as it starts in it;
# config.cby's changes (look NAME VALUE) over it; the minimal style's when
# that's chosen, the changes kept; forgotten as config.cby's read again.
#
#   tests/look.sh ./cabpatch
set -eu

STYLE=cabby
. "$(dirname "$0")/lib.sh"
LOOK=$XDG_CONFIG_HOME/cabby/look

# (the Cabby config's run: its rules there)
wait_until rules cabrider
[ -f "$LOOK" ] || fail "no look written: $(ls "$XDG_CONFIG_HOME")"
grep -qx "cards yes" "$LOOK" && grep -qx "accent #89b4fa" "$LOOK" && grep -qx "card_radius 12" "$LOOK" || fail "the Cabby style's look: $(cat "$LOOK")"
echo "ok   the Cabby style's look, written for Cabby programs"

msg look accent "#f5c2e7" >/dev/null
grep -qx "accent #f5c2e7" "$LOOK" || fail "look accent: changed: $(grep accent "$LOOK")"
[ "$(grep -c '^accent ' "$LOOK")" = 1 ] || fail "one accent, not two"
said=$(msg look nonsense 1)
echo "$said" | grep -q "^look background|card" || fail "a name it doesn't know: said so: $said"
echo "ok   config.cby's change (look accent), over the style's; a name it doesn't know, refused"

msg style minimal >/dev/null
grep -qx "cards no" "$LOOK" && grep -qx "card_radius 0" "$LOOK" || fail "the minimal style's look: $(cat "$LOOK")"
grep -qx "accent #f5c2e7" "$LOOK" || fail "the change kept, in the minimal style"
echo "ok   the minimal style's look, the change kept"

Before=$(stat -c %Y.%s "$LOOK")
sleep 1.1
msg look accent "#f5c2e7" >/dev/null
[ "$(stat -c %Y.%s "$LOOK")" = "$Before" ] || fail "an unchanged look written again (programs would read it again for nothing)"
echo "ok   an unchanged look not written again"
