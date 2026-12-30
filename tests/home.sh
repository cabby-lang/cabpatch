#!/bin/sh
# Cabpatch Home (home/home.cby) run as a phone (CABBY_GUI_PHONE) by a script,
# with no screen, its apps a computer's (pretend .desktop files, in
# tests/home/apps): the first pages made from them, an app opened, the pages
# swiped, every app swiped up and one found and opened, the control
# centre, an app's menu, arranging, the colours, all of it kept.
#
#   tests/home.sh ./cabpatch-home
set -u
HOME_APP=${1:-./cabpatch-home}
case $HOME_APP in /*) ;; *) HOME_APP=$PWD/$HOME_APP ;; esac
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
export HOME=$WORK/home XDG_CONFIG_HOME=$WORK/config XDG_DATA_HOME=$HERE/home/apps XDG_DATA_DIRS=/nowhere
export CABHOME_TELL=1 CABHOME_LOG=$WORK/launched CABBY_GUI_PHONE=390x844
export SDL_VIDEO_DRIVER=${SDL_VIDEO_DRIVER:-offscreen}
mkdir -p "$HOME"
: >"$CABHOME_LOG"
fails=0
fail() { echo "FAIL: $1"; fails=$((fails + 1)); }
ok() { echo "ok   $1"; }
shot() { [ -n "${SHOTS:-}" ] && echo "shot $SHOTS/home-$1.png;" || true; }
run() { CABBY_GUI_SCRIPT="wait 100; $1 close" "$HOME_APP" >"$WORK/said" 2>&1 || fail "the window: $1"; }
said() { grep -qx -- "$1" "$WORK/said"; }
launched() { sleep 0.3; grep -qx "launched $1" "$CABHOME_LOG"; }
kept() { grep -q -- "$1" "$XDG_CONFIG_HOME/cabhome/settings" 2>/dev/null; }

# the first time: the Cabby apps on the first page (CabLife first, A to Z),
# the phone's everyday ones on the second, its dock; an app tapped, opened
run "$(shot first) press 1 69 212; wait 300;"
said "launch cablife.desktop" || fail "the first page's first app (CabLife), tapped"
launched cablife || fail "CabLife opened (its Exec)"
run "press 1 80 760; wait 300;"
launched phone || fail "the dock's first (Phone), tapped: $(cat "$WORK/said")"
ok "the first page, the Cabby apps; the dock, the phone's: tapped, opened"

# the pages swiped, and back; the dots tapped
run "pan 1 -200 0; wait 300; $(shot second) press 1 69 212; wait 300; pan 1 200 0; wait 300;"
said "page 2" || fail "swiped left: the second page"
launched photos || fail "the second page's first app (Photos)"
said "page 1" || fail "swiped right: the first page again"
run "press 1 203 711; wait 300;"
said "tap dot" || fail "a page's dot, tapped"
ok "the pages swiped, a dot tapped"

# swiped up: every app; found by typing, and opened with Enter; a letter
# down the side tapped; swiped down again
run "pan 1 0 -300; wait 400; $(shot apps) key c; key a; key l; wait 100; $(shot found) key enter; wait 300;"
said "mode apps" || fail "swiped up: every app"
launched calculator || fail "'cal' typed, and Enter: Calculator: $(cat "$CABHOME_LOG")"
run "pan 1 0 -300; wait 400; pan 1 0 300; wait 400;"
said "gesture close apps" && said "mode home" || fail "swiped down from the top of the apps: home again"
ok "every app: swiped up, one found and opened, swiped away"

# swiped down: the control centre (on a computer, its switches open
# nothing, and there's no torch); Back closes it
run "pan 1 0 300; wait 400; $(shot control) press 1 100 120; wait 100; key escape; wait 300;"
said "mode control" || fail "swiped down: the control centre"
said "system wifi" || fail "Wi-Fi tapped: Android's panel asked for"
said "mode home" || fail "Back: the control centre closed"
ok "the control centre: swiped down, Wi-Fi tapped, Back"

# an app held: its menu; Take off home; from every app, Put on home and
# in the dock
run "hold 1 152 212; wait 100; $(shot menu) press 1 100 364; wait 100;"
said "off home cabmail.desktop" || fail "CabMail held, Take off home"
kept "CABBY;cablife.desktop;cabread" || fail "the page kept without CabMail: $(cat "$XDG_CONFIG_HOME/cabhome/settings")"
run "pan 1 0 -300; wait 400; key z; key o; wait 100; hold 1 69 200; wait 100; press 1 860 350; press 1 200 350; wait 100;"
said "on home zoom.desktop page 1" || fail "Zoom, from every app: Put on home"
kept "zoom.desktop" || fail "Zoom kept on home"
ok "an app's menu: taken off home, put on home"

# arranging: the background held; an app tapped, then another: they change
# places; the colours, light; Done: all of it kept
run "hold 1 200 560; wait 100; press 1 69 160; press 1 152 160; wait 100; press 1 270 760; wait 50; $(shot arranging) press 1 340 34; wait 300; $(shot light)"
said "mode arrange" || fail "the background held: arranging"
said "swapped cablife.desktop cabread.desktop" || fail "CabLife tapped, then CabRead: they change places: $(cat "$WORK/said")"
kept "CABBY;cabread.desktop;cablife.desktop" || fail "the change of places kept"
kept "theme light" || fail "light colours, kept"
run "$(shot light-again)"
ok "arranging: two apps changed places, light colours, kept for next time"

# arranging, dragged: the first app (CabRead, since the change of places)
# drawn to the fourth place, and kept there
run "hold 1 200 560; wait 100; swipe 69 160 250 0; wait 900; $(shot dragged)"
said "dragged cabread.desktop to 4" || fail "CabRead dragged to the fourth place: $(grep -E 'drag|gesture' "$WORK/said")"
kept "CABBY;cablife.desktop;cabrider.desktop;cabstave.desktop;cabread.desktop" || fail "dragged: kept there ($(head -1 "$XDG_CONFIG_HOME/cabhome/settings"))"
ok "arranging: an app dragged to another place"

# arranging, the dock: its last app's − (out of it, onto the page); an app
# tapped, then the dock's empty place (in it); another dragged onto the
# dock, full (in it, and the one there onto the page)
run "hold 1 200 560; wait 100; $(shot arranging-dock) press 1 341 509; wait 50; press 1 69 145; press 1 320 531; wait 50; swipe 152 145 0 386; wait 900; $(shot docked)"
said "out of dock camera.desktop" || fail "the dock's last app's −: out of the dock ($(grep dock "$WORK/said"))"
said "in dock cablife.desktop at 4" || fail "CabLife tapped, then the dock's empty place: in the dock ($(grep dock "$WORK/said"))"
said "in dock cabstave.desktop at 2" || fail "CabStave dragged onto the dock's second place: in it ($(grep -E 'dock|drag' "$WORK/said"))"
grep -q "^dock.*;cabstave.desktop;.*;cablife.desktop$" "$XDG_CONFIG_HOME/cabhome/settings" || fail "the dock kept ($(grep dock "$XDG_CONFIG_HOME/cabhome/settings"))"
ok "arranging: the dock's apps taken out, an app tapped into it, one dragged onto it"

# CabLife's next event on the clock card (as CabLife shares it): tapped,
# CabLife; the control centre's notifications (pretend ones): one opened,
# one cleared, all cleared; Home pressed: everything closed, the first page
mkdir -p "$XDG_CONFIG_HOME" "$WORK/shared/cabby/shared/cablife"
printf 'Tomorrow 4pm · Lesson with Ada' >"$WORK/shared/cabby/shared/cablife/next"
NOW=$(date +%s)
printf 'k1\tmessages.desktop\tMessages\tAnna\tSee you at 3\t%s\t1\nk2\tmaps.desktop\tMaps\tDriving\t2h left\t%s\t0\n' $((NOW - 300)) $((NOW - 7200)) >"$WORK/notices"
: >"$CABHOME_LOG"
XDG_DATA_HOME_WAS=$XDG_DATA_HOME
export XDG_DATA_HOME=$WORK/shared XDG_DATA_DIRS=$HERE/home/apps CABBY_NOTICES=$WORK/notices
run "$(shot next) press 1 200 100; wait 300; pan 1 0 300; wait 400; $(shot notices) press 1 150 479; wait 400; pan 1 0 300; wait 400; press 1 340 479; wait 100; press 1 327 432; wait 100; key escape; wait 300; pan 1 -200 0; wait 300; key home; wait 300;"
launched cablife || fail "the next event tapped: CabLife ($(cat "$WORK/said" | head -3))"
said "open notice k1" && grep -qx "opened k1" "$WORK/notices.done" || fail "a notification tapped: opened"
grep -qx "dismissed k1" "$WORK/notices.done" || fail "a notification's ×: cleared"
grep -qx "dismissed all" "$WORK/notices.done" || fail "Clear all"
said "page 2" && said "home key" && [ "$(grep '^page ' "$WORK/said" | tail -1)" = "page 1" ] || fail "Home pressed: $(grep -E 'page|home' "$WORK/said")"
ok "CabLife's next event, tapped; notifications opened and cleared; Home pressed"
unset CABBY_NOTICES
export XDG_DATA_HOME=$XDG_DATA_HOME_WAS XDG_DATA_DIRS=/nowhere

# widgets: arranging, the page's Widgets: the search bar and this month
# turned on, kept; on the home screen under the clock; the search bar
# tapped, typed in, and Enter: the web searched in CabWeb
: >"$CABHOME_LOG"
run "hold 1 200 560; wait 100; press 1 318 597; wait 100; $(shot widgets-sheet) press 1 200 407; press 1 200 463; wait 50; press 1 317 533; wait 50; press 1 337 33; wait 300; $(shot widgets) press 1 200 165; wait 50; key l; key u; key t; key e; key space; key s; wait 50; key enter; wait 300;"
said "tap widget toggle search" && said "tap widget toggle month" || fail "the widgets turned on: $(grep tap "$WORK/said")"
kept "^widgets clock;search;month|" || fail "the page's widgets kept: $(grep widgets "$XDG_CONFIG_HOME/cabhome/settings")"
said "web https://duckduckgo.com/?q=lute+s in cabweb.desktop" || fail "the search bar: typed, Enter, searched in CabWeb ($(grep -E 'tap|web' "$WORK/said"))"
launched cabweb || fail "CabWeb opened with the search"
ok "widgets: the search bar and this month on the page; the web searched from it, in CabWeb"

[ $fails -eq 0 ] && echo "Cabpatch Home: all passed" || echo "Cabpatch Home: $fails failed"
[ $fails -eq 0 ]
