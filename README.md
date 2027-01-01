# Cabpatch

A tiling window manager for Wayland, written in
[Cabby](https://github.com/cabby-lang/cabby): light and quick, with simple
animations, and everything a tiling window manager needs (tiling,
workspaces, floating windows, fullscreen, several screens, keys of your
own). Its settings, its widgets and its scripts are Cabby too.

It's written in Cabby all the way down to wlroots, the library Sway is
built on, with no C of its own.

## Building

You need Cabby 1.98.0 or newer, clang, pkg-config, and wlroots 0.20, 0.19
or 0.18 with Wayland, wayland-protocols and xkbcommon. On Arch:

```
sudo pacman -S wlroots0.20 wayland wayland-protocols libxkbcommon clang
make
```

On Debian 13 (trixie: wlroots 0.18; Debian's next has 0.20), from the
start, with Cabby built too if you haven't got it:

```
# what Cabby and Cabpatch build with, and a terminal and launcher for the keys
sudo apt install build-essential clang llvm pkg-config libffi-dev git \
    libwlroots-0.18-dev libwayland-dev libwayland-bin wayland-protocols libxkbcommon-dev \
    foot fuzzel

# Cabby (the parts Cabpatch needs), on the PATH
git clone https://github.com/cabby-lang/cabby ~/cabby
make -C ~/cabby cabby lib/libcabbyrt.a lib/libcabbyprocesses.a lib/libcabbyprocesses.so lib/processes.link
echo 'export PATH="$HOME/cabby:$PATH"' >> ~/.bashrc
export PATH="$HOME/cabby:$PATH"

# Cabpatch
git clone https://github.com/cabby-lang/cabpatch ~/cabpatch
cd ~/cabpatch
make
make test        # optional: starts it with no screen and checks it
```

`cabby` stays on the PATH because Cabpatch runs your settings with it.
On Debian's next (sid), the same with `libwlroots-0.20-dev`; `make` uses
the newest wlroots it finds.

`make` first writes `bindings/wlroots.hby`: the parts of wlroots, Wayland
and xkbcommon that Cabpatch uses, as Cabby declarations, made by
`cabby bind` from the headers on your computer and each place and size
checked by clang. Then it compiles `cabpatch`.


## Other programs, part of the suite: cabpatch-portal

`cabpatch-portal` (started by the config, and by D-Bus when it's first
asked) is the desktop's half of what other programs ask of it, through
xdg-desktop-portal:

* **Choosing files**: any program's Open and Save dialogs (Firefox, GTK's,
  Qt's, Flatpaks) are CabRider (`cabrider --choose`).
* **Light or dark, and the accent colour**: the look's, told again as the
  scheme changes, so GNOME's programs and Firefox follow it.
* **GTK's and Qt's colours**: written from the look as it changes. GTK 3
  and 4 get them in `~/.config/gtk-3.0/gtk.css` and `gtk-4.0/gtk.css`
  (between two lines of Cabpatch's: the rest of the file is yours). Qt's
  programs (Anki, mGBA) get a palette for qt5ct and qt6ct, used when one
  of them is installed (`sudo apt install qt5ct qt6ct`): Cabpatch then sets
  `QT_QPA_PLATFORMTHEME` for the programs it starts, unless it's set
  already.

`make install` puts it where xdg-desktop-portal and D-Bus find it, and
`cabpatch-portals.conf` says to use it in Cabpatch's session. Log out and
back in once after installing, so the portal starts afresh.

## On a phone: Cabpatch Home

Cabpatch Home (`home/`) is a home screen for an Android phone, in
Cabpatch's look. `make apk` makes `cabpatch-home.apk` (it needs Cabby
1.118.0 or newer, with its runtime built for Android: Cabby's
`android/README.md`). Put it on the phone (`adb install -r
cabpatch-home.apk`, or copy it there and open it), press Home, and choose
Cabpatch Home. To make it the phone's own, go to Android's Settings, Apps,
Default apps, Home app.

* **The home pages**: their widgets (a clock card: tap it for the Clock
  app; along its foot, CabLife's next event, if CabLife's on the phone,
  and tapped, CabLife), a card of apps, and the dock. Swipe left and right between pages; the dots show
  which page you're on. At first the Cabby apps are on the first page,
  the phone's everyday apps on the second, and Phone, Messages, Cabweb
  (or the browser) and Camera in the dock.
* **Swipe up**: every app, the Cabby apps first, then A to Z under their
  letters, with a box to find one (type, then Enter opens the first found)
  and the letters down the side to jump to one. Swipe down from the top
  of the list to go back.
* **The Cabby apps' icons**: Home's own tiles, a colour and a line
  drawing for each (CabAsk, CabCall, CabChord, CabDrum, CabInstall,
  CabLife, CabMail, CabMessage, CabRead, CabRider, CabStave, Cabtalk,
  CabTune, Cabview, Cabweb, CabBus and the rest), always, in place of
  the app's own icon, so they all look alike. Other apps show their own.
* **Swipe down**: the control centre. Wi-Fi, Bluetooth and Do not disturb
  show whether they're on, and tapping one opens Android's own panel for
  it (Android lets only its own panels switch those). The torch switches
  straight away. Brightness and volume are sliders: brightness asks once
  for permission to change system settings. Under them, your
  notifications: tap one to open it, its × to clear it, or Clear all (the
  first time, Allow gives Home notification access in Android's
  settings). Android's own shade and its settings are a tap away.
* **Long press an app**: Open, Put in the dock (or Take out of the dock),
  Take off home, Arrange home, App info, Uninstall. In every app: Put on
  home, Put in the dock.
* **Long press the background**: arranging. Drag an app to where it
  goes; or tap an app, then another to swap them, or an empty place (on
  another page, too) to move it there. The dock is there too, under the
  page: drag an app onto it, or tap an app then one of its empty places
  (dropped on a full dock, it takes that place, and the app there goes
  onto the page). The − on a dock app takes it out of the dock (onto the
  page); the − on a page's app takes it off home. **Widgets** turns a
  page's widgets on and off: the clock, a **search bar** (tap it, type, and
  Enter: the web searched, or the address gone to, in CabWeb; with Cabby
  1.134.0) and this **month**. Add pages and remove empty ones, and choose the wallpaper
  (hills, waves, plain, or a picture of your own), the style (Cabby's
  coloured cards, or Minimal) and the colours (dark, light, or the look
  file's). Done keeps it all.
* **Back**, or **Home** pressed while it's showing, closes what's open,
  and goes to the first page.

`make cabpatch-home` makes the same program for a computer, with the
desktop's own apps, to try it and test it (`tests/home.sh`;
`CABBY_GUI_PHONE=390x844 ./cabpatch-home` shows it at a phone's size).

## Installing everything

Cabpatch, cabbar and CabRider find each other by their names, on the
PATH, and Cabpatch runs your config.cby with `cabby`, so install all four,
Cabby first (the others are built with it):

```
cd cabby && make && sudo make install && cd ..
cd cabpatch && make && sudo make install && cd ..
cd cabbar && make && sudo make install && cd ..
cd cabrider && make && sudo make install && cd ..
```

They go in `/usr/local/bin` (`make install PREFIX=/usr` for `/usr/bin`),
and Cabpatch's session in `/usr/share/wayland-sessions`, so a login screen
(GDM, SDDM, tuigreet) offers Cabpatch beside Sway. `sudo make uninstall`
in each takes it out again. After a `git pull`, the same lines again bring
them up to date.

Sharing the screen (a video call, a browser's "share your screen") and
pictures of it through the desktop portal are xdg-desktop-portal-wlr's, as
in Sway: install it (`xdg-desktop-portal-wlr`, and `xdg-desktop-portal-gtk`
for choosing files, on Arch and Debian). Cabpatch's `make install` says
which portals its session uses (`cabpatch-portals.conf`) and that cabbar's
picker chooses the screen to share (`/etc/xdg/xdg-desktop-portal-wlr/cabpatch`:
a card on each screen, Share or Cancel); and Cabpatch tells D-Bus and
systemd where it is as it starts, so they start the portal for it.

## Running

From a text console (not inside another desktop), logged in as yourself,
or chosen at a login screen once it's installed:

```
cabpatch                    # (./cabpatch, before it's installed)
cabpatch -s "waybar"        # with a command to run once it has started
cabpatch -c test.cby        # with other settings than ~/.config/cabpatch/config.cby
```

What Cabpatch says, and what every program it starts says (cabbar,
CabRider, a crash's last words), goes to `~/.local/state/cabpatch/cabpatch.log`,
the time before's kept as `cabpatch.log.old`: the place to look when
something goes wrong (`CABPATCH_LOG=-` leaves it on the terminal).

Or inside Sway or another Wayland desktop, where it opens as a window, which
is handy for trying it out.

### Two styles

The first time it starts, Cabpatch asks which style to begin in, and
writes a `config.cby` for it (started from a display manager, where
there's no one to ask, it's the minimal one):

* **Minimal**, as a fresh Sway looks: square windows, each program drawing
  its own title; a plain bar along the top (`cabbar minimal`) with the
  workspaces and a line of what the computer's doing; a menu of programs
  along the top when it's asked for (`cabbar menu`, as dmenu); no
  animations.
* **Cabby style**: cabbar as the bar, with its launcher, control centre and
  notifications; windows with round corners and a title in cabbar's look
  (a card with the title and a ✕, drawn by Cabpatch for programs that let
  it, which most do); windows sliding and fading in; and a wallpaper
  (`cabbar wallpaper`).
* **Desktop**: Cabby style's look, but windows float and overlap, as on a
  Mac or Windows. Each opens at its own size, a little down and along from
  the last; it's dragged by its title and resized by its edges; its title
  has – (put away: `minimise`), □ (fill the screen less the bars, or back:
  `fill`, or a double click on the title) and ✕. The keys are Cabby
  style's (Alt), with Desktop style's own besides: Alt+Ctrl+Up fills,
  Alt+Ctrl+Down puts away, Alt+` goes through the windows (`cycle`),
  those put away too, and Alt+F4 closes. `raise APP` brings a program's
  window back (for a dock). A program a rule tiles (`tile`), or one turned
  to tiling (Alt+Shift+space), tiles as in Cabby style.

Each config is written for the computer it's on, from what's installed
there, the Cabby programs first (a Sway config isn't read: Cabpatch's are
its own): the terminal (Cabemu, else foot, else `$TERMINAL`, else one
that's installed); CabRider as what opens folders and Cabview as what opens
pictures, where they're installed (`xdg-mime`, for every program that
asks); the keyboard's layout (Debian's `/etc/default/keyboard`, or X's
`/etc/X11/xorg.conf.d/00-keyboard.conf`, which Arch's localectl writes);
the sound keys (`cabbar osd volume up` and the rest, which change it and
show a card for a moment, or whichever of wpctl, pactl or amixer is
installed); the brightness keys (a laptop's backlight: `cabbar osd
brightness up`, or brightnessctl); the media keys (playerctl); Print and
Shift+Print for a picture of the screen, or of a part of it (`cabbar shot
screen` and `cabbar shot`'s chooser, with grim; or grim and slurp); and
idling (locked after five minutes, the screens off after ten). The screens
are placed side by side, and Cabsettings' Screens page arranges them.
Install something later, and `cabpatch --new-config` writes it in;
`cabpatch --print-config minimal` (or `cabby`) shows what it would write,
writing nothing.

All three styles have the same keys: Alt as the modifier, as in a usual
Sway config (see Keys); Desktop style has a few of its own besides. `./cabpatch --style minimal`, `--style
cabby` or `--style desktop` chooses without asking, and `./cabpatch
--new-config minimal` (or `cabby`, or `desktop`) writes another style's
config later, keeping yours as `config.cby.old`. Both
need [cabbar](https://github.com/cabby-lang/cabbar) installed.

A login screen (Cabgreet, or any that lists `/usr/share/wayland-sessions`)
offers all three: **Cabpatch (Cabby style)** runs `cabpatch --style cabby`,
**Cabpatch (minimal)** runs `cabpatch --style minimal`, and **Cabpatch
(Desktop style)** `cabpatch --style desktop`. The style chosen is the one
you get: if `config.cby` is in another style, the one chosen has its own
config beside it, `config-cabby.cby`, `config-minimal.cby` or
`config-desktop.cby`, written
the first time it's chosen and kept after, so each keeps its settings.
Cabgreet remembers which you chose last, and has it chosen first next
time.

## Keys

The keys a first config binds (Alt with them; `str Mod = "Super"` in
config.cby for the Super key instead):

| Keys | What they do |
| --- | --- |
| Alt+Return | a terminal (`$TERMINAL`, or alacritty) |
| Alt+d | the programs: the launcher (Cabby style), or the menu (minimal) |
| Alt+Shift+f | CabRider, the file browser |
| Alt+Shift+h | the keys, in cabbar's help (`cabbar keys`) |
| Alt+Escape | lock the screen (cablock) |
| Alt+c | cabbar's control centre, with the keys (Tab, the arrows, Enter, Escape) |
| Alt+n | cabbar's notifications, with the keys |
| Alt+k | cabbar's on-screen keyboard (shown, or hidden again) |
| Alt+Shift+k | the next keyboard layout (the bar shows which) |
| Alt+Shift+q | close the window |
| Alt+Shift+e | lock, log out, restart or power off |
| Alt+Left, Right, Up, Down | focus the window that way |
| Alt+Shift+Left, Right, Up, Down | move the window that way (swap places with the one there) |
| Alt+Ctrl+Left, Alt+Ctrl+Right | the window narrower, wider (its share of its split; master and stack: the master's) |
| Alt+b, Alt+v | the next window opens beside this one (right), or below it; again to leave it to the layout |
| Alt+e | smart tiling, or master and stack |
| Alt+w, Alt+s | tabs, or stacked: the window and those beside it in one place, one shown at a time; again, a split again |
| Alt+Shift+Return | the window the master: half the screen, on the left (smart: the rest on the right, as they were) |
| Alt+f | fullscreen |
| Alt+Shift+space | floating, or tiled again |
| Alt+space | focus from a floating window to a tiled one, or the other way |
| Alt+1 … Alt+9, Alt+0 | go to a workspace (1 to 10) |
| Alt+Tab | the workspaces side by side, a picture of each (cabbar's carousel: the arrows, Enter) |
| Alt+Shift+1 … 0 | move the window there |
| Alt+period, Alt+comma | work on the next screen, the one before |
| Alt+Shift+period, Alt+Shift+comma | move the window to the next screen, the one before |
| Alt+Shift+r | run the settings again |
| the sound keys | louder, quieter, muted; the microphone muted (`pactl`) |
| Alt with the mouse | move a floating window (left button) or resize it (right); a tiled one dragged swaps with the one it's dropped on, and with the right button, smart tiling's lines beside it follow |

A window can be dragged by its title, too: Cabpatch's (Cabby style) or the
program's own. The screen locks after five minutes left alone, the screens
go off after ten (on again at a key or the mouse), and it locks before the
computer sleeps: Cabpatch's own idling, as swayidle does it
(`cabpatch.idle 300, "lock"`, `cabpatch.idle 600, "screens off"`,
`cabpatch.lock_before_sleep true`; the lock program's cablock, or swaylock
if there's no cablock). A program playing a film holds it off while its
window's on a screen (not from a workspace that isn't shown); `cabpatch msg
idle` says the steps, how long it's been idle, and what's holding it off.
Mod+Escape locks now. (Cabby programs before Cabby 1.96.0 held it off
whenever they were open: a bar, for good. Build them again with 1.96.0.)

Sway's tabs and stacking are Alt+w and Alt+s here too, and its splits
Alt+b and Alt+v (below). With no config at all, Cabpatch's
own keys are Super with j, k, h, l and the rest (`cabpatch msg keys` lists
what's bound).

**Smart tiling** (`cabpatch.layout "smart"`, the first config's): a new
window splits the one with the keys in two, along its longest side: side
by side if it's wider than it's tall, one above the other if it's taller,
so windows spiral inwards. Which side it opens on is the side of that window
the pointer's in (the right half, the right; the bottom half, below), or
after it with the pointer elsewhere. `next left|right|up|down` says where
the next one goes instead, the half it'll take lit (Alt+b: right, Alt+v:
down, Sway's splith and splitv; said again, it's left to the layout). A
window closed gives its room to the one beside it. With smart gaps
(`cabpatch.smart_gaps true`), a window alone on its workspace has no gaps
round it, nor a border. Alt with the right button, on a tiled window, drags the lines beside it.
**Tabs** (`tabs`, Alt+w): the window and those beside it in its split,
in one place, one shown at a time, their titles on a bar above (click
one, or Alt+Left and Right, to show it); a new window opened there is
another tab. **Stacked** (`stacking`, Alt+s): the same, a title on a row
of its own each (Alt+Up and Down). Said again, they're a split again.
`cabpatch.layout "master"` (or Alt+e, or `layout
toggle`) tiles as a master and a stack instead: the new window the master,
on the left, the rest stacked on the right.
Windows that ask to float float: dialogs, splash screens (LibreOffice's,
with no frame round them), tool palettes, and a Wayland window that can
only be one size. A window slides to its new place
and fades in when it opens, and changing workspace slides the windows
across, the bars staying put (`cabpatch.animations 0` in your settings
turns that off; the number is how long it takes, in milliseconds). With
several screens a workspace slides a little way and fades, so it doesn't
cross onto the next screen.

**Accessibility.** `cabpatch.accessibility true`, first in your
config.cby (before the programs it starts, so they're readable):

* gives the screen reader its keys: Cabpatch is
  `org.freedesktop.a11y.Manager` on the session bus, as GNOME, KDE and
  niri are, so Orca is told of keys as they're pressed (to say what's
  typed), and the keys it grabs (Orca's own: Insert, or Caps Lock in its
  laptop layout, with another key) are its alone, kept from the window
  and from Cabpatch's keys. Its modifier pressed twice quickly is the key
  itself (Caps Lock twice: capitals). It's told of keys over the bus to
  it alone, not to anyone listening;
* starts Orca, the screen reader, if it's installed (`sudo pacman -S
  orca`, `sudo apt install orca`; it needs `xkbcomp` too: `xorg-xkbcomp`,
  `x11-xkb-utils`) and isn't running;
* asks the programs started after it to be readable: the accessibility
  bus is told it's on with a screen reader, GTK's and GNOME's setting
  (`toolkit-accessibility`, which Firefox and Chromium look at) is turned
  on, and `QT_ACCESSIBILITY=1` and `ACCESSIBILITY_ENABLED=1` (Electron's)
  are set for them;
* plays a sound when it's ready (the freedesktop sound theme's, with
  `pw-play`, `paplay` or `canberra-gtk-play`), so you can hear the
  desktop's started;
* turns the animations off: nothing slides or fades.

Cabby's gui windows (CabRider, Texting...) are read with nothing more to
do. `cabpatch.accessibility false` (or `cabpatch msg accessibility off`)
turns it off again, and Orca with it; `accessibility?` says which (and
how many screen readers are told of keys: `on 1 told of keys`).

Programs can type, too, as on-screen keyboards do (and wtype):
Cabpatch has `zwp_virtual_keyboard_v1`.
What's still to come is under "Still to come".

Windows can be a little see-through, the wallpaper showing behind them:
`cabpatch.opacity 0.96` (1.0 is solid), and `cabpatch.unfocused_opacity
0.92` for those without the keyboard. Cabby style starts with those; a
full-screen window is always solid.

While a menu's open (cabbar's launcher, control centre or notifications,
or fuzzel: anything above the windows that takes the keyboard) the
windows fade, so it stands out: `cabpatch.menu_fade 0.3`, Cabby style's,
is mostly see-through, and 1.0 doesn't fade them. Cabsettings' Looks page
has it as "Windows behind a menu".

**Cabby's keyboards.** Besides every layout XKB has, Cabpatch brings four
of its own, the layout `cabby` with a variant each: `greek` (polytonic:
the breathings, accents and iota subscript on dead keys, as XKB's
polytonic Greek has them; θ on q, ψ on y, υ on u, and ; on c; whole in
itself, so a keyboard file of your own for XKB's Greek doesn't change it), `latin` (US keys; AltGr with a vowel gives it
with a macron, ā, and with Shift, Ā), `german` (QWERTZ, as Germany's
standard is) and `oldenglish` (US keys; AltGr gives the macrons, and q æ,
z ǣ, t þ, d ð, w ƿ, c ċ, g ġ, n ⁊). On Latin and Old English AltGr+minus
is a macron for whatever letter comes next, and AltGr+period a dot above.
`make install` puts them in `/etc/xkb/symbols/cabby`, where xkbcommon
looks, so Sway can have them too. With more than one layout, cabbar's bar
shows which is typed with, and a click on it changes it.

**Several screens.** Each screen shows a workspace of its own: the first
shows 1, the next 2, and so on. The keys work on the screen you're on:
`Super+3` shows workspace 3 there, or, if another screen is showing it
already, takes you to that screen. Clicking a screen, or a window on it,
works on that screen; `Super+period` and `Super+comma` go to the next one
and the one before. Each screen has its own bars. Where each is, its
mode and its scale are config.cby's (`cabpatch.output "HDMI-A-1", 1920, 0`,
`cabpatch.output_mode "HDMI-A-1", "2560x1440@144"`,
`cabpatch.output_scale "eDP-1", 1.5`), or Cabsettings' Screens page's.
A screen can be turned (`cabpatch.output_rotation "HDMI-A-1", 90`).

**Pens and touchscreens.** A drawing tablet's pen goes over the screen
it's for: a pen display (a Huion Kamvas, a Wacom Cintiq) over the screen
made by its maker, found by itself, or the one `cabpatch.pen_screen
"HDMI-A-1"` says (`"all"`: every screen, for a tablet beside the
keyboard). A touchscreen's fingers likewise (`cabpatch.touch_screen`; a
laptop's goes on its own screen). Turn the screen, and the pen and fingers
turn with it: the tip stays where the pen is, with nothing to set again.
A program that takes a tablet's pen (Krita, GIMP, Inkscape, Xournal++) is
given it, with its pressure, tilt and buttons; any other, a mouse (the tip
the left button, the pen's buttons the right and middle). A program that
takes touch is given the fingers; any other, the first finger as a mouse.
`cabpatch msg inputs` says which tablets and touchscreens there are, and
each one's screen.

Bars, launchers and backgrounds work as in Sway (layer-shell): Waybar keeps
its room at the edge and windows tile in the rest, a fullscreen window
covers the bar, and a launcher (fuzzel, wofi) has the keyboard while it's
open. Waybar's `sway/…` modules ask Sway itself, so they show nothing here;
the rest (clock, battery, network, sound, tray) work.

**X11 programs** (those not written for Wayland: some older programs,
games, Steam) are shown through XWayland, as in Sway: tiled, focused and
made fullscreen like any other, their menus where they put them. It starts
the first time one is opened, so it costs nothing until then; Cabpatch
sets `DISPLAY` for the programs it starts. It needs Xwayland installed
(`xorg-xwayland` on Arch, `xwayland` on Debian) and wlroots built with it
(Arch's and Debian's are); `cabpatch msg xwayland?` says whether it's on.
In Cabby style an X window gets Cabpatch's header unless it draws its own
title. Rules match an X program by its class (`rule Steam float`).

**Updating Cabpatch keeps your settings.** When a new Cabpatch has
settings your config.cby doesn't set yet, it adds them as it starts, at
the end of your settings (before `return 0`), each as a new config would
set it with what's said of it, under a line saying what was added; the
file as it was is kept as config.cby.before-update. Nothing of yours is
changed, and only settings there's one of are added (not key bindings,
rules or programs started: yours are yours).

Ctrl+Alt+F1 to F12 change to another virtual terminal, as on any Linux
desktop: a text console, or another desktop, and back again to Cabpatch's
(started from tty1, it's Ctrl+Alt+F1). On a laptop whose top row is media
keys first, that's Ctrl+Alt+Fn+F2 and so on. They can't be bound to
anything else, and work while the screen's locked too (the lock stays).

## Settings

Cabpatch's settings are a Cabby program, `~/.config/cabpatch/config.cby`,
which it runs once it has started. The first start writes one to change,
in the style you chose; a setting is a line:

```
use local cabpatch

int main {
	cabpatch.gap 8
	cabpatch.border 2
	cabpatch.layout "smart"          // or "master"
	cabpatch.smart_gaps true         // a window alone: no gaps, nor a border
	cabpatch.ratio 0.55              // the master's share (master and stack)
	cabpatch.color "focused", "#5c9eeb"
	cabpatch.style "cabby"           // or "minimal"
	cabpatch.corners 6               // how round (0: square)
	cabpatch.keyboard "us,cabby", ",greek", "grp:ctrl_space_toggle"   // Ctrl+Space changes between them
	cabpatch.keyboard_repeat 600, 25 // a held key repeats after 600 ms, 25 times a second
	cabpatch.output "HDMI-A-1", 1920, 0
	cabpatch.drag "Alt"              // Alt with the mouse moves and resizes windows
	cabpatch.focus_follows_mouse true   // the keys go to the window the pointer moves into
	cabpatch.idle 300, "lock"        // locked when left five minutes ("screens off", or a command)
	cabpatch.mouse_speed 0.3         // and natural_scrolling, tap_to_click, left_handed
	cabpatch.cursor "Adwaita", 32
	cabpatch.bind "Super+b", "spawn firefox"
	cabpatch.rule "firefox", "workspace 3"   // Firefox always opens on 3 ("workspace 3 follow": and takes you there)
	cabpatch.unbind "Super+space"
	cabpatch.spawn "waybar"
	return 0
}
```

**The look of Cabby programs.** CabRider, Cabemu, Cabview, Cabsettings,
cabbar and every other Cabby program (Cabby 1.93 or newer) are drawn with
one look, which Cabpatch writes for them to `~/.config/cabby/look`: the
Cabby style's (cards apart, round, Catppuccin's colors, the desktop through
the gaps) or the minimal style's (one window, square, solid, i3's colors).
`cabpatch.look "accent", "#f5c2e7"` changes one of it (its names:
background, card, field, border, button, track, text, subtext, faint,
accent, on_accent, good, needs_you, danger, warm, radius, card_radius, gap,
cards, see_through, animations); programs see a change within a couple of
seconds, as they're running.

**Colours: a light scheme and a dark one.** `cabpatch.scheme "daylight",
"mocha"` gives everything its colours (Cabpatch's own, and every Cabby
program's look): the first scheme for the light style, the second for the
dark, and the control centre's **Dark style** tile (or `cabpatch msg dark
on|off|toggle`) chooses which shows, remembered for next time. The schemes:
light, "daylight" (from the Mac's), "silver" (the Mac's light greys, with
its graphite accent), "latte" (Catppuccin's light one, Mocha's other half)
and "paper" (from GNOME's); dark, "mocha" (Catppuccin's, Cabby style's
own), "graphite" (from the Mac's), "slate" (from GNOME's) and "i3"
(minimal's own). Given one scheme alone, it's always that one. A scheme
is colours only: the style keeps its shapes. `cabpatch.color` and
`cabpatch.look` lines still change a part of it. Other programs are told
whether it's light or dark too (GTK's `color-scheme` setting, which GTK
programs and web pages' `prefers-color-scheme` follow).

**Widgets on the desktop.** `cabpatch.widget "clock", "top right"` puts a
widget on the desktop, under the windows: a Cabby program of its own, in
a corner or along an edge (`"bottom left 40"`: 40 pixels in). Cabpatch's
own are `clock`, `month` (this month, today ringed), `note` (a note, kept as
you type it) and `system` (the processors, memory, disk and battery); your
own go in `~/.config/cabpatch/widgets` (a Cabby file, `use widgets`: see
Cabby's `lib/widgets.md`), or by their path. They're started once the
config has run; take a line out, or change where it says, and save, and
the next reload takes it away or moves it. `cabpatch msg widgets` lists
those running.

Alt+Shift+r (or `cabpatch msg reload`) runs it again: Cabpatch's own keys
come back first, then yours (a first config unbinds Cabpatch's own, with
`cabpatch.unbind_all`, and binds its own). Because it's a program, a setting can depend on
anything (the time of day, the computer's name, what's installed).

`cabpatch.cby`, beside it, is written by Cabpatch each time it starts, so it
always matches the Cabpatch running. It has a function for each setting,
and `cabpatch.windows`, `cabpatch.keys`, `cabpatch.current_workspace` and
`cabpatch.run` (any command) for scripts of your own, which can
`use local cabpatch` too. Mistakes in a setting are printed in Cabpatch's
output.

## Commands

Everything the keys do, and more, can be sent from a script or a terminal
while Cabpatch runs:

```
cabpatch msg spawn firefox
cabpatch msg workspace 3
cabpatch msg ratio +0.05     # (ratio 0.6: the master's share)
cabpatch msg gap 12
cabpatch msg color focused "#e0a050"
cabpatch msg bind Super+b spawn firefox
cabpatch msg windows        # one line a window: app, workspace, x y width height
cabpatch msg widgets        # one line a widget running: where, and its file
cabpatch msg workspaces     # one line a workspace: 1 HDMI-A-1 focused 2 (its screen, state, windows)
cabpatch msg screens        # one line a screen: HDMI-A-1 0 0 1920 1080 1 focused
cabpatch msg outputs        # and its scale, mode, modes, make and model: HDMI-A-1 0 0 1920 1080 1 1920x1080@60 1920x1080@60,1280x720@60 Dell U2419H
cabpatch msg inputs         # the tablets and touchscreens, and their screens: tablet HDMI-A-1 HUION Kamvas Pro 16 Pen
cabpatch msg mouse          # the mouse's and touchpad's settings and the cursor's: speed 0, natural_scrolling no, ... cursor_size 24
cabpatch msg mouse cursor_size 32   # (and speed, natural_scrolling, left_handed, tap, cursor_theme)
cabpatch msg keyboard?      # the layouts, the one typed with "active", the options and repeating: us active, cabby(greek), options -, repeat 600 25
cabpatch msg keyboard next  # the next layout typed with (prev, or its number); msg repeat 600 25
cabpatch msg idle 300 lock   # idling's steps (msg idle says them); msg lock locks now; msg screens off|on
cabpatch msg startup        # what happened as it started, and when: a slow login's gaps
cabpatch msg subscribe      # stays connected: a line ("workspaces") each time something changes
cabpatch msg tell launcher else spawn cabbar launcher
```

`tell WHAT` tells the programs that asked to be told things to do
(`subscribe tells`, as cabbar's bar does) to do WHAT: cabbar shows its
launcher, its session's choices or the keys at once, with no program
started for it. If nothing's listening, what's after `else` is done
instead. It's what Cabby style's Super+d and Super+Shift+e are.

The commands are `spawn`, `close`, `focus next|prev|left|right|up|down|toggle`,
`swap next|prev|left|right|up|down` (and `move left|right|up|down`),
`master`, `workspace N` (1 to 10), `move N`, `screen next|prev|NAME`,
`move screen next|prev|NAME`, `fullscreen`, `float`, `ratio N` or
`ratio ±N` (smart: the window's share of its split), `layout smart|master|toggle` (`layout?`),
`next left|right|up|down|none` (`next?`), `tabs`, `stacking`, `smart_gaps true|false`, `gap N`, `border N`, `color background|border|focused|header #rrggbb`,
`style minimal|cabby|desktop`, `minimise`, `fill`, `raise APP`, `cycle` (or `cycle prev`), `corners N`, `keyboard LAYOUT [VARIANT [OPTIONS]]`
(`-` for none: `keyboard us,gr - grp:ctrl_space_toggle`), `output NAME X Y` (`output NAME mode 1920x1080@60`, `output NAME scale 1.5`),
`animations MS`, `focus_follows_mouse on|off`, `pointer X Y` (the pointer moved there, as the mouse would; `pointer?` says where it is), `button down|up` (the left button pressed or let go, as the mouse's would be), `accessibility on|off` (`accessibility?`), `xwayland?` (X11 programs shown, and on which DISPLAY), `keys?` (what the keys go to now), `opacity N` (`opacity unfocused N`), `menu_fade N` (`menu_fade` alone: as set, and as faded now), `rule APP borderless|border|headerless|header|float|tile|workspace N|follow` (how a program's
windows are treated, a program's rules adding up: `borderless` takes away the border and its lit edge, `headerless` the header, each on its own: `rule cabrider borderless headerless`; `rule firefox workspace 3` opens its windows on workspace 3, wherever you are, and with `follow` takes you there; a dialog stays with its window), `rules`, `bind KEYS COMMAND`, `unbind KEYS` (`unbind all`), `keys`, `pass_next` (the next key, within 15 seconds, goes to the window with the keys even if it's bound: Cabsettings asking for new keys), `reload`,
`once COMMAND` (spawned the first time only: Sway's `exec`, where `spawn`
is its `exec_always`), `drag Alt|Super|none` (the modifier that drags a
window with the mouse), `locked?`,
`windows`, `layers` (the bars and launchers on show), `workspaces`,
`screens`, `outputs`, `mouse`, `subscribe` (`subscribe tells`), `tell WHAT [else COMMAND]`, `version` and `exit`.
They go through a socket, `$XDG_RUNTIME_DIR/cabpatch.wayland-N.sock`.

## Tests

`make test` starts Cabpatch with no screen (wlroots' headless backend),
opens two foot terminals in it, and checks the tiling, focus, workspaces,
fullscreen, the settings script, Waybar and fuzzel through `cabpatch msg`;
then again with two pretend screens, for each screen's workspace, moving
between them, and `subscribe`; and a third time in Cabby style (its first
config, Cabpatch's own titles and corners, the keys by direction, the
keyboard and screens' places, and `--new-config`), taking pictures of
both styles with grim; smart tiling (tests/smart.sh, and its tree on its
own, tests/tiling.cby); and the screen locked by swaylock (and held locked
when swaylock's killed), idle told to swayidle, and `once`.
GitHub runs it on Arch, Debian 13 and Debian's next for every change.

## Still to come

More of Sway's: tabs within tabs.

For accessibility: the mouse's place, for a screen reader to read what's
under it (`org.freedesktop.a11y.PointerLocator`); high contrast, larger
text and cursor, sticky keys, and a magnifier. (cabbar's panels are read
part by part already: Cabby 1.88.0.)
