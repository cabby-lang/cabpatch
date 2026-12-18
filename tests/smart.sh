#!/bin/sh
# The smart layout: each new window splits the focused one along its
# longest side, on the side of it the pointer's in; `next` says where the
# next one goes instead; a window closed gives its room back; one alone
# has no gaps nor a border (smart gaps).
#
#   tests/smart.sh ./cabpatch
set -eu

. "$(dirname "$0")/lib.sh"

msg layout smart >/dev/null
[ "$(msg layout?)" = smart ] || fail "layout smart: $(msg layout?)"
msg gap 10 >/dev/null
msg border 2 >/dev/null

# a window's place: X Y W H
at() { msg windows | grep "^$1 " | cut -d' ' -f3-6; }
x() { at "$1" | cut -d' ' -f1; }
y() { at "$1" | cut -d' ' -f2; }
w() { at "$1" | cut -d' ' -f3; }
h() { at "$1" | cut -d' ' -f4; }
open() {
	Had=$(lines_of "$(msg windows)")
	msg spawn foot --app-id "$1" >/dev/null
	wait_for $((Had + 1))
	sleep 0.2
}
# the pointer put at a share (in hundredths) across and down a window
point() {
	msg pointer $(($(x "$1") + $(w "$1") * $2 / 100)) $(($(y "$1") + $(h "$1") * $3 / 100)) >/dev/null
	sleep 0.1
}
SCREEN_W=$(msg screens | head -1 | cut -d' ' -f4)

open a
[ "$(x a)" = 0 ] && [ "$(w a)" = "$SCREEN_W" ] || fail "one window alone: no gaps (smart gaps): $(at a), the screen $SCREEN_W wide"
echo "ok   one window alone: no gaps round it"

# the pointer in a's right half: b beside it, on the right
point a 75 50
open b
[ "$(x b)" -gt "$(x a)" ] && [ "$(y b)" = "$(y a)" ] || fail "b on a's right: a $(at a), b $(at b)"
[ "$(x a)" = 10 ] || fail "two: the gaps back: $(at a)"
echo "ok   a wide window split side by side, the new one on the pointer's side (right)"

# b is tall now: the pointer low in it, c below it
point b 50 80
open c
[ "$(x c)" = "$(x b)" ] && [ "$(y c)" -gt "$(y b)" ] || fail "c below b: b $(at b), c $(at c)"
echo "ok   a tall window split one above the other, the new one on the pointer's side (below)"

# a's tall too now: the pointer high in it, d above it
point a 50 20
open d
[ "$(x d)" = "$(x a)" ] && [ "$(y d)" -lt "$(y a)" ] || fail "d above a: a $(at a), d $(at d)"
echo "ok   and above, the pointer high in it"
# d closed (the pointer into it gives it the keys)
point d 50 50
msg close >/dev/null
wait_for 3
[ "$(y a)" = 10 ] || fail "d closed: a has its room back: $(at a)"
echo "ok   a window closed: the one beside it has the room back"

# said beforehand: next up, the pointer anywhere; then as it was
point a 50 90
msg next up >/dev/null
[ "$(msg next?)" = up ] || fail "next up: $(msg next?)"
open e
[ "$(x e)" = "$(x a)" ] && [ "$(y e)" -lt "$(y a)" ] || fail "next up: e above a: a $(at a), e $(at e)"
[ "$(msg next?)" = none ] || fail "next, once used, forgotten: $(msg next?)"
msg next down >/dev/null
msg next down >/dev/null
[ "$(msg next?)" = none ] || fail "next down twice: none: $(msg next?)"
echo "ok   next up: the new one above, whatever the pointer; then forgotten (and said twice, none)"

# the focused one bigger
point e 50 50
Was=$(h e)
msg ratio +0.1 >/dev/null
sleep 0.1
[ "$(h e)" -gt "$Was" ] || fail "ratio +0.1: e taller: $Was, then $(h e)"
echo "ok   ratio: the focused window's share of its split, bigger"

# the master: c, small, made half the screen, on the left; the rest on the right
point c 50 50
msg master >/dev/null
sleep 0.1
[ "$(x c)" = 10 ] && [ "$(w c)" -ge $((SCREEN_W / 2 - 20)) ] && [ "$(x a)" -gt "$(x c)" ] || fail "master: c the left half: c $(at c), a $(at a)"
echo "ok   master: the window half the screen, on the left, the rest on the right"

# master and stack, and back
msg layout toggle >/dev/null
[ "$(msg layout?)" = master ] || fail "layout toggle: $(msg layout?)"
msg layout smart >/dev/null
case $(msg layout sideways) in "smart, master or toggle"*) ;; *) fail "layout sideways is answered" ;; esac
echo "ok   layout toggle, and back"
echo "all passed"
