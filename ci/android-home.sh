#!/bin/bash
# Cabpatch Home on Android, in the emulator (CI's android job): installed
# and started (its test hook, CABHOME_TELL, saying what it does); the
# phone's apps found; swiped up for every app, and down for the control
# centre; its screens shown in the log as text (by Cabby's
# tests/android/look.py), and checked.
set -u
cd "$(dirname "$0")/.."
LOOK=${LOOK:-/opt/cabby/tests/android/look.py}
PKG=org.cabby.cabpatchhome
APK=cabpatch-home.apk
mkdir -p shots
adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 1; done'
adb shell settings put global hide_error_dialogs 1 2>/dev/null || true
adb install -r "$APK" || exit 1
# (it can be the phone's Home: Android lists it as one)
adb shell cmd package query-activities -a android.intent.action.MAIN -c android.intent.category.HOME | grep -q "$PKG" \
	&& echo "ok: Android offers it as a home screen" || { echo "MISSING: Android doesn't offer it as a home screen"; fail_home=1; }
sleep 10
adb logcat -c
adb shell am start -W -n "$PKG/org.cabby.app.CabbyActivity" -e CABHOME_TELL 1
sleep 12
adb exec-out screencap -p > shots/home-android.png
echo "--- Cabpatch Home"
python3 "$LOOK" shots/home-android.png || true
# swiped up from the middle (not the edge: that's Android's own), then Back
# (a tap on the wallpaper first, which does nothing: the first touch after
# it starts; and swiped again if the first didn't take)
SIZE=$(adb shell wm size | grep -o '[0-9]*x[0-9]*' | tail -1)
W=${SIZE%x*}
H=${SIZE#*x}
adb shell input tap $((W / 2)) $((H * 3 / 5))
sleep 2
adb shell input swipe $((W / 2)) $((H * 2 / 3)) $((W / 2)) $((H / 4)) 300
sleep 3
if ! adb logcat -d -s cabby:V | grep -q "mode apps"; then
	echo "(not up the first time: again, from higher)"
	adb logcat -d -s cabby:V | grep -v glBind | tail -5
	adb shell input swipe $((W / 2)) $((H / 2)) $((W / 2)) $((H / 6)) 300
	sleep 3
fi
adb exec-out screencap -p > shots/home-android-apps.png
echo "--- every app"
python3 "$LOOK" shots/home-android-apps.png || true
adb shell input keyevent KEYCODE_BACK
sleep 2
adb shell input swipe $((W / 2)) $((H / 3)) $((W / 2)) $((H * 3 / 4)) 250
sleep 3
adb exec-out screencap -p > shots/home-android-control.png
echo "--- the control centre"
python3 "$LOOK" shots/home-android-control.png || true
adb shell input keyevent KEYCODE_BACK
sleep 2
adb logcat -d > shots/home-android-logcat.txt
grep -E " cabby |$PKG|AndroidRuntime| F DEBUG" shots/home-android-logcat.txt | grep -v "glBind" | tail -40
fail=${fail_home:-0}
adb shell pidof "$PKG" >/dev/null && echo "ok: it runs" || { echo "MISSING: it isn't running"; fail=1; }
for want in "apps [1-9][0-9]*, pages 2, dock [0-9]" "mode apps" "mode control" "mode home"; do
	if grep -qE " cabby +: $want" shots/home-android-logcat.txt; then
		echo "ok: $want"
	else
		echo "MISSING: $want"; fail=1
	fi
done
exit $fail
