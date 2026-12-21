#!/bin/sh
# cabpatch-portal, on a D-Bus session of its own: the look's settings
# (light or dark, the accent colour) answered and told again when the look
# changes; GTK's and Qt's colours written, a gtk.css of yours kept; and a
# file chosen (a stand-in for cabrider --choose, which prints a path).
#
#   tests/portal.sh ./cabpatch-portal
set -eu
PORTAL=${1:-./cabpatch-portal}
case $PORTAL in /*) ;; *) PORTAL=$PWD/$PORTAL ;; esac
if ! command -v dbus-run-session >/dev/null || ! command -v gdbus >/dev/null; then
	echo "skip cabpatch-portal (no dbus-run-session or gdbus)"
	exit 0
fi
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
export XDG_CONFIG_HOME=$WORK/config
mkdir -p "$XDG_CONFIG_HOME/cabby" "$XDG_CONFIG_HOME/gtk-4.0" "$WORK/bin"
printf 'background #11111b\ncard #1e1e2e\ntext #cdd6f4\naccent #89b4fa\non_accent #11111b\n' >"$XDG_CONFIG_HOME/cabby/look"
printf '/* mine */\nwindow { padding: 1px; }\n' >"$XDG_CONFIG_HOME/gtk-4.0/gtk.css"
# (CabRider's stand-in: chooses a file, as cabrider --choose prints it)
printf '#!/bin/sh\necho "$@" > %s/asked\necho "/home/tom/Music/a song.flac"\n' "$WORK" >"$WORK/bin/cabrider"
chmod +x "$WORK/bin/cabrider"
export PATH=$WORK/bin:$PATH

cat >"$WORK/run.sh" <<EOF
"$PORTAL" >"$WORK/portal.log" 2>&1 &
P=\$!
n=0
until gdbus call --session -d org.freedesktop.DBus -o /org/freedesktop/DBus -m org.freedesktop.DBus.NameHasOwner org.freedesktop.impl.portal.desktop.cabpatch 2>/dev/null | grep -q true; do
	[ \$n -lt 200 ] || { echo "it didn't start"; cat "$WORK/portal.log"; exit 1; }
	sleep 0.1; n=\$((n + 1))
done
call() { gdbus call --session -d org.freedesktop.impl.portal.desktop.cabpatch -o /org/freedesktop/portal/desktop -m "\$@"; }
call org.freedesktop.impl.portal.Settings.ReadAll "['org.freedesktop.*']" >"$WORK/all"
call org.freedesktop.impl.portal.Settings.Read org.freedesktop.appearance color-scheme >"$WORK/dark"
gdbus monitor --session -d org.freedesktop.impl.portal.desktop.cabpatch >"$WORK/told" &
M=\$!
sleep 1
sed -i 's/background #11111b/background #ececef/' "$XDG_CONFIG_HOME/cabby/look"
sleep 4
call org.freedesktop.impl.portal.Settings.Read org.freedesktop.appearance color-scheme >"$WORK/light"
call org.freedesktop.impl.portal.FileChooser.OpenFile /org/freedesktop/portal/desktop/request/1_1/t org.example.Test "" "Open a song" "{'multiple': <true>}" >"$WORK/chose"
kill \$M \$P
EOF
dbus-run-session -- sh "$WORK/run.sh" 2>"$WORK/err" || { cat "$WORK/err"; echo "FAIL: cabpatch-portal's session"; exit 1; }

fail() { echo "FAIL: $*"; exit 1; }
grep -q "'color-scheme': <uint32 1>" "$WORK/all" || fail "ReadAll: dark: $(cat "$WORK/all")"
grep -q "accent-color': <(0.537" "$WORK/all" || fail "ReadAll: the accent: $(cat "$WORK/all")"
grep -q "uint32 1" "$WORK/dark" || fail "Read: dark: $(cat "$WORK/dark")"
grep -q "uint32 2" "$WORK/light" || fail "the look light: Read says so: $(cat "$WORK/light")"
grep -q "SettingChanged" "$WORK/told" || fail "the look light: SettingChanged told: $(cat "$WORK/told")"
echo "ok   settings: dark, the accent, and light when the look is (told)"
grep -q "window_bg_color #ececef" "$XDG_CONFIG_HOME/gtk-4.0/gtk.css" || fail "GTK 4's colours: $(cat "$XDG_CONFIG_HOME/gtk-4.0/gtk.css")"
grep -q "window { padding: 1px; }" "$XDG_CONFIG_HOME/gtk-4.0/gtk.css" || fail "a gtk.css of yours kept"
[ "$(grep -c 'cabpatch: end' "$XDG_CONFIG_HOME/gtk-4.0/gtk.css")" = 1 ] || fail "GTK 4's colours written once, not added again"
grep -q "theme_selected_bg_color #89b4fa" "$XDG_CONFIG_HOME/gtk-3.0/gtk.css" || fail "GTK 3's colours"
grep -q "^active_colors=#ff" "$XDG_CONFIG_HOME/qt6ct/colors/cabpatch.conf" || fail "Qt's palette"
grep -q "^custom_palette=true" "$XDG_CONFIG_HOME/qt5ct/qt5ct.conf" || fail "qt5ct pointed at it"
echo "ok   GTK's and Qt's colours, the look's (a gtk.css of yours kept)"
grep -q "uint32 0" "$WORK/chose" && grep -q "file:///home/tom/Music/a%20song.flac" "$WORK/chose" || fail "a file chosen: $(cat "$WORK/chose")"
grep -q -- "--choose --multiple --title Open a song" "$WORK/asked" || fail "CabRider asked: $(cat "$WORK/asked")"
echo "ok   a file chosen, by CabRider (cabrider --choose --multiple)"
