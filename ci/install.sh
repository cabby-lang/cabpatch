#!/bin/sh
# What Cabpatch builds and tests with, on Arch or Debian: the newest
# wlroots the distribution has, Wayland, xkbcommon, clang, and foot (with a
# font) to open windows in the tests, with Waybar and fuzzel for layer-shell,
# grim for pictures of the styles, swaylock and swayidle, and wtype to type
# with (a program's keyboard: the screen reader's keys are tested with it),
# and Xwayland with xeyes, an X11 program to show; and SDL 3, for Cabby's
# gui, whose windows drag and drop between each other in tests/dnd.sh.
set -eu
. /etc/os-release
case $ID in
arch)
	pacman -Syu --noconfirm --needed base-devel clang llvm git libffi pkgconf \
		wlroots0.20 wayland wayland-protocols libxkbcommon valgrind foot ttf-dejavu \
		fuzzel waybar procps-ng dbus grim swaylock swayidle wtype \
		xorg-xwayland xorg-xeyes sdl3 libdecor
	;;
debian | ubuntu)
	export DEBIAN_FRONTEND=noninteractive
	apt-get update
	WLROOTS=$(apt-cache search --names-only '^libwlroots-0\.[0-9]+-dev$' | cut -d' ' -f1 | sort -V | tail -1)
	echo "wlroots: $WLROOTS"
	apt-get install -y build-essential clang llvm pkg-config libffi-dev git procps valgrind \
		"$WLROOTS" libwayland-dev libwayland-bin wayland-protocols libxkbcommon-dev \
		foot fuzzel fonts-dejavu-core waybar dbus grim swaylock swayidle wtype \
		xwayland x11-apps libsdl3-dev
	# (libdecor, as a desktop has it: SDL draws a window's own title with it)
	apt-get install -y libdecor-0-0 libdecor-0-plugin-1-gtk || apt-get install -y libdecor-0-0 || true
	;;
*)
	echo "install.sh: no list for $ID"
	exit 1
	;;
esac
# (a machine id, for a D-Bus session: Waybar wants one)
dbus-uuidgen --ensure
