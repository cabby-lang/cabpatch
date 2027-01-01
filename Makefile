# Cabpatch: a tiling window manager for Wayland, in Cabby.
#
#   make            cabpatch, compiled (the bindings first)
#   make bindings   wlroots, Wayland and xkbcommon as Cabby declarations,
#                   from the headers installed here (cabby bind), each
#                   place and size checked by clang
#   make check      type- and ownership-check Cabpatch
#   make install    into $(PREFIX)/bin (/usr/local/bin), and a session for
#                   login screens (GDM, SDDM, tuigreet) in $(SESSIONS)
#   make uninstall  takes them out again
#   make test       start it with no screen (wlroots' headless backend),
#                   with one pretend screen and then two, and check what it does
#   make apk        cabpatch-home.apk: Cabpatch Home, a phone's home screen in
#                   Cabpatch's look (home/), as an Android app
#
# Needs Cabby 1.98.0 or newer (camera, for the cameras' kept settings; dbus.try_system; cabby bind), clang, pkg-config, and
# wlroots 0.20, 0.19 or 0.18 with its headers (wlroots0.20 on Arch,
# libwlroots-0.18-dev on Debian 13), Wayland,
# wayland-protocols and xkbcommon. X11 programs are shown (XWayland) if
# wlroots was built with it, and Xwayland is installed when they start.

CABBY   ?= cabby
PREFIX  ?= /usr/local
# (login screens look here, not under /usr/local)
SESSIONS ?= /usr/share/wayland-sessions
# the newest wlroots installed (0.20, 0.19 or 0.18)
WLROOTS ?= $(firstword $(foreach v,0.20 0.19 0.18,$(shell pkg-config --exists wlroots-$(v) && echo wlroots-$(v))))
BUILD   := build
INCLUDE := $(BUILD)/include
PROTOCOLS := $(shell pkg-config --variable=pkgdatadir wayland-protocols)
# XWayland, for X11 programs: if wlroots has it (XWAYLAND=false: built without)
XWAYLAND ?= $(shell pkg-config --variable=have_xwayland $(WLROOTS))
SCANNER   := $(shell pkg-config --variable=wayland_scanner wayland-scanner)
CFLAGS_C  := -I$(INCLUDE) -DWLR_USE_UNSTABLE $(shell pkg-config --cflags $(WLROOTS) wayland-server xkbcommon)

# what Cabpatch uses of wlroots (and what they need comes too)
HEADERS := wayland-server-core.h xkbcommon/xkbcommon.h \
	wlr/backend.h wlr/backend/session.h wlr/render/allocator.h wlr/render/wlr_renderer.h wlr/util/log.h wlr/util/box.h \
	wlr/types/wlr_compositor.h wlr/types/wlr_subcompositor.h wlr/types/wlr_data_device.h \
	wlr/types/wlr_output.h wlr/types/wlr_output_layout.h wlr/types/wlr_scene.h \
	wlr/types/wlr_input_device.h wlr/types/wlr_keyboard.h wlr/types/wlr_pointer.h \
	wlr/types/wlr_cursor.h wlr/types/wlr_xcursor_manager.h wlr/types/wlr_seat.h \
	wlr/types/wlr_xdg_shell.h wlr/types/wlr_layer_shell_v1.h wlr/types/wlr_xdg_output_v1.h \
	wlr/interfaces/wlr_buffer.h wlr/types/wlr_xdg_decoration_v1.h wlr/types/wlr_screencopy_v1.h \
	wlr/types/wlr_session_lock_v1.h wlr/types/wlr_idle_notify_v1.h wlr/types/wlr_idle_inhibit_v1.h \
	wlr/types/wlr_virtual_keyboard_v1.h wlr/types/wlr_tablet_tool.h wlr/types/wlr_tablet_v2.h \
	wlr/types/wlr_touch.h
ifeq ($(XWAYLAND),true)
HEADERS += wlr/xwayland.h
XWAYLAND_CODE := src/xwayland/with.cby.in
else
XWAYLAND_CODE := src/xwayland/without.cby.in
endif

SOURCES := $(wildcard src/*.cby src/*.hby) $(BUILD)/embedded.cby $(BUILD)/versions.cby $(BUILD)/xwayland.cby

all: cabpatch cabpatch-portal

# the desktop portal's half that's Cabpatch's (portal/portal.cby): needs no wlroots
cabpatch-portal: portal/portal.cby
	$(CABBY) -c portal/portal.cby -o $@

$(INCLUDE)/xdg-shell-protocol.h:
	mkdir -p $(INCLUDE)
	$(SCANNER) server-header $(PROTOCOLS)/stable/xdg-shell/xdg-shell.xml $@

# (the lock, idle and idle-inhibit protocols' headers, for wlroots' own to include)
$(INCLUDE)/ext-session-lock-v1-protocol.h:
	mkdir -p $(INCLUDE)
	$(SCANNER) server-header $(PROTOCOLS)/staging/ext-session-lock/ext-session-lock-v1.xml $@

$(INCLUDE)/ext-idle-notify-v1-protocol.h:
	mkdir -p $(INCLUDE)
	$(SCANNER) server-header $(PROTOCOLS)/staging/ext-idle-notify/ext-idle-notify-v1.xml $@

$(INCLUDE)/idle-inhibit-unstable-v1-protocol.h:
	mkdir -p $(INCLUDE)
	$(SCANNER) server-header $(PROTOCOLS)/unstable/idle-inhibit/idle-inhibit-unstable-v1.xml $@

# (tablet-v2's, for wlroots' tablet header: the stable protocol's name, as
# 0.19 on includes it, and the unstable one's, as 0.18 does)
$(INCLUDE)/tablet-v2-protocol.h:
	mkdir -p $(INCLUDE)
	if [ -f $(PROTOCOLS)/stable/tablet/tablet-v2.xml ]; then \
		$(SCANNER) server-header $(PROTOCOLS)/stable/tablet/tablet-v2.xml $@; \
	else $(SCANNER) server-header $(PROTOCOLS)/unstable/tablet/tablet-unstable-v2.xml $@; fi
	cp $@ $(INCLUDE)/tablet-unstable-v2-protocol.h

$(INCLUDE)/xdg-decoration-unstable-v1-protocol.h:
	mkdir -p $(INCLUDE)
	$(SCANNER) server-header $(PROTOCOLS)/unstable/xdg-decoration/xdg-decoration-unstable-v1.xml $@

# layer-shell (bars, launchers, backgrounds): wlroots' protocol, kept here as
# Sway keeps it, since not every distribution installs it
$(INCLUDE)/wlr-layer-shell-unstable-v1-protocol.h: protocols/wlr-layer-shell-unstable-v1.xml
	mkdir -p $(INCLUDE)
	$(SCANNER) server-header $< $@

# config/cabpatch.cby (the settings' functions), and config/minimal.cby and
# config/cabby.cby and config/desktop.cby (the first settings, in each style), kept in Cabpatch
# as text, to write beside a config
EMBED = awk -v name=$(1) 'BEGIN { printf "str embedded.%s {\n\treturn \"", name } \
	{ gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); gsub(/\t/, "\\t"); printf "%s\\n", $$0 } \
	END { printf "\"\n}\n\n" }' $(2)

$(BUILD)/embedded.cby: config/cabpatch.cby config/minimal.cby config/cabby.cby config/desktop.cby Makefile
	mkdir -p $(BUILD)
	{ echo "// written by make, from config/: change those"; echo; \
	  $(call EMBED,helper,config/cabpatch.cby); $(call EMBED,minimal,config/minimal.cby); \
	  $(call EMBED,cabby,config/cabby.cby); $(call EMBED,desktop,config/desktop.cby); } > $@

# what differs between wlroots' versions, as Cabby code: 0.19 and newer
# want a buffer of the program's own let go of by the program
# (wlr_buffer_finish), 0.18 does it itself
$(BUILD)/versions.cby: Makefile
	mkdir -p $(BUILD)
	{ echo "// written by make, for $(WLROOTS)"; echo; echo "use local ../bindings/wlroots"; echo; \
	  echo "void versions.finish_buffer address wlr_buffer Buffer {"; \
	  if [ "$(WLROOTS)" = wlroots-0.18 ]; then echo "	// (wlroots 0.18 does it itself)"; \
	  else echo "	wlr_buffer_finish Buffer"; fi; echo "}"; echo; \
	  echo "// whether a surface's program takes touch, and tablets' pens (0.18: the seat or tablet first)"; \
	  echo "bool versions.accepts_touch address wlr_surface Surface, address wlr_seat Seat {"; \
	  if [ "$(WLROOTS)" = wlroots-0.18 ]; then echo "	return wlr_surface_accepts_touch Seat, Surface"; \
	  else echo "	return wlr_surface_accepts_touch Surface, Seat"; fi; echo "}"; echo; \
	  echo "bool versions.accepts_tablet address wlr_surface Surface, address wlr_tablet_v2_tablet Tablet {"; \
	  if [ "$(WLROOTS)" = wlroots-0.18 ]; then echo "	return wlr_surface_accepts_tablet_v2 Tablet, Surface"; \
	  else echo "	return wlr_surface_accepts_tablet_v2 Surface, Tablet"; fi; echo "}"; } > $@

# Cabpatch's use of XWayland: its own, or the same functions doing nothing
# (and what an X window says it is, which wlroots 0.19 and newer tell)
XWAYLAND_TYPES := src/xwayland/types-none.cby.in
ifeq ($(XWAYLAND),true)
ifneq ($(WLROOTS),wlroots-0.18)
XWAYLAND_TYPES := src/xwayland/types.cby.in
endif
endif
$(BUILD)/xwayland.cby: $(XWAYLAND_CODE) $(XWAYLAND_TYPES) Makefile
	mkdir -p $(BUILD)
	{ echo "// written by make, from $(XWAYLAND_CODE) and $(XWAYLAND_TYPES): change those"; echo; cat $(XWAYLAND_CODE) $(XWAYLAND_TYPES); } > $@

bindings: bindings/wlroots.hby

bindings/wlroots.hby: $(INCLUDE)/xdg-shell-protocol.h $(INCLUDE)/wlr-layer-shell-unstable-v1-protocol.h \
		$(INCLUDE)/xdg-decoration-unstable-v1-protocol.h $(INCLUDE)/ext-session-lock-v1-protocol.h \
		$(INCLUDE)/ext-idle-notify-v1-protocol.h $(INCLUDE)/idle-inhibit-unstable-v1-protocol.h \
		$(INCLUDE)/tablet-v2-protocol.h Makefile
	mkdir -p bindings
	$(CABBY) bind $(HEADERS) --pkg $(WLROOTS) --from wlr/ --from wayland-server --from wayland-util --from xkbcommon/xkbcommon.h \
		-o $@ --check $(BUILD)/check.c -- $(CFLAGS_C)
	clang -c $(BUILD)/check.c -o $(BUILD)/check.o $(CFLAGS_C)

# Cabpatch Home: a phone's home screen in Cabpatch's look (home/home.cby).
# make apk: cabpatch-home.apk, the Android app, made a home screen
# (--app-home), so the phone's Home can be it; cabpatch-home: the same on
# a computer, with the desktop's own apps, to try and test (tests/home.sh).
# Needs Cabby 1.118.0 or newer (desktop.apps, desktop.notices), and its runtime built for
# Android for the app (Cabby's android/README.md)
HOME_SOURCES := home/home.cby home/looks.cby

cabpatch-home: $(HOME_SOURCES)
	$(CABBY) -c home/home.cby -o $@

apk: cabpatch-home.apk

cabpatch-home.apk: $(HOME_SOURCES)
	$(CABBY) -c home/home.cby --android --app-home --app-name "Cabpatch Home" --app-id org.cabby.cabpatchhome -o $@

check: bindings/wlroots.hby $(BUILD)/embedded.cby $(BUILD)/versions.cby $(BUILD)/xwayland.cby
	$(CABBY) --check src/cabpatch.cby
	cp config/cabpatch.cby config/minimal.cby config/cabby.cby config/desktop.cby $(BUILD)/
	$(CABBY) --check $(BUILD)/minimal.cby
	$(CABBY) --check $(BUILD)/cabby.cby
	$(CABBY) --check $(BUILD)/desktop.cby
	$(CABBY) --check portal/portal.cby
	for W in widgets/*.cby; do $(CABBY) --check $$W || exit 1; done
	$(CABBY) --style portal/portal.cby
	$(CABBY) --check home/home.cby
	$(CABBY) --style $(HOME_SOURCES)

cabpatch: bindings/wlroots.hby $(SOURCES)
	$(CABBY) -c src/cabpatch.cby -o $@

test: cabpatch cabpatch-portal cabpatch-home
	UPDATE_DIR=$$(mktemp -d) $(CABBY) tests/update.cby
	tests/portal.sh ./cabpatch-portal
	tests/home.sh ./cabpatch-home
	tests/run.sh ./cabpatch
	tests/screens.sh ./cabpatch
	tests/styles.sh ./cabpatch
	tests/lock.sh ./cabpatch
	tests/frames.sh ./cabpatch
	tests/a11y.sh ./cabpatch
	tests/xwayland.sh ./cabpatch
	tests/focus_mouse.sh ./cabpatch
	tests/once.sh ./cabpatch
	tests/widgets.sh ./cabpatch
	tests/dnd.sh ./cabpatch
	tests/cover.sh ./cabpatch
	tests/idle.sh ./cabpatch
	tests/pass.sh ./cabpatch
	tests/look.sh ./cabpatch
	tests/smart.sh ./cabpatch
	tests/tabs.sh ./cabpatch
	tests/desktop.sh ./cabpatch
	STYLE=minimal tests/suite.sh ./cabpatch
	STYLE=cabby tests/suite.sh ./cabpatch
	STYLE=minimal BARE=1 tests/suite.sh ./cabpatch

install: cabpatch cabpatch-portal
	install -Dm755 cabpatch $(DESTDIR)$(PREFIX)/bin/cabpatch
	install -Dm755 cabpatch-portal $(DESTDIR)$(PREFIX)/bin/cabpatch-portal
	install -Dm644 data/cabpatch.portal $(DESTDIR)$(PREFIX)/share/xdg-desktop-portal/portals/cabpatch.portal
	mkdir -p $(BUILD)
	sed 's|@BINDIR@|$(PREFIX)/bin|' data/org.freedesktop.impl.portal.desktop.cabpatch.service > $(BUILD)/portal.service
	install -Dm644 $(BUILD)/portal.service $(DESTDIR)$(PREFIX)/share/dbus-1/services/org.freedesktop.impl.portal.desktop.cabpatch.service
	install -Dm644 cabpatch.desktop $(DESTDIR)$(SESSIONS)/cabpatch.desktop
	install -Dm644 cabpatch-minimal.desktop $(DESTDIR)$(SESSIONS)/cabpatch-minimal.desktop
	install -Dm644 cabpatch-desktop.desktop $(DESTDIR)$(SESSIONS)/cabpatch-desktop.desktop
	install -Dm644 data/cabpatch-portals.conf $(DESTDIR)$(PREFIX)/share/xdg-desktop-portal/cabpatch-portals.conf
	install -Dm644 data/xdpw-cabpatch $(DESTDIR)/etc/xdg/xdg-desktop-portal-wlr/cabpatch
	@# (the widgets: cabpatch.widget "clock", "top right")
	for W in widgets/*.cby; do install -Dm644 $$W $(DESTDIR)$(PREFIX)/share/cabpatch/widgets/$$(basename $$W); done
	@# (Cabby's keyboards, where xkbcommon looks besides its own: any program, and Sway, can have them)
	install -Dm644 data/xkb/symbols/cabby $(DESTDIR)/etc/xkb/symbols/cabby

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabpatch-portal $(DESTDIR)$(PREFIX)/share/xdg-desktop-portal/portals/cabpatch.portal $(DESTDIR)$(PREFIX)/share/dbus-1/services/org.freedesktop.impl.portal.desktop.cabpatch.service
	rm -f $(DESTDIR)$(PREFIX)/bin/cabpatch $(DESTDIR)$(SESSIONS)/cabpatch.desktop $(DESTDIR)$(SESSIONS)/cabpatch-minimal.desktop $(DESTDIR)$(SESSIONS)/cabpatch-desktop.desktop
	rm -f $(DESTDIR)$(PREFIX)/share/xdg-desktop-portal/cabpatch-portals.conf $(DESTDIR)/etc/xdg/xdg-desktop-portal-wlr/cabpatch
	rm -f $(DESTDIR)/etc/xkb/symbols/cabby
	rm -rf $(DESTDIR)$(PREFIX)/share/cabpatch/widgets

clean:
	rm -rf $(BUILD) bindings cabpatch cabpatch-portal cabpatch-home cabpatch-home.apk

.PHONY: all bindings check test install uninstall clean apk

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabpatch-portal cabpatch-home cabpatch-home.apk cabpatch: $(CABBY_BUILT)
