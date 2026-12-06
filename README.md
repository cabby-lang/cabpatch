# Cabpatch

A tiling window manager for Wayland, written in
[Cabby](https://github.com/cabby-lang/cabby): light and quick, with simple
animations, and everything a tiling window manager needs (tiling,
workspaces, floating windows, fullscreen, several screens, keys of your
own). Its settings, its widgets and its scripts are Cabby too.

It's written in Cabby all the way down to wlroots, the library Sway is
built on, with no C of its own.

## Building

You need Cabby 1.81.1 or newer, clang, pkg-config, and wlroots 0.20, 0.19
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

## Running

From a text console (not inside another desktop), logged in as yourself:

```
./cabpatch
./cabpatch -s "waybar"      # with a command to run once it has started
./cabpatch -c test.cby      # with other settings than ~/.config/cabpatch/config.cby
```

Or inside Sway or another Wayland desktop, where it opens as a window, which
is handy for trying it out.

## Keys

| Keys | What they do |
| --- | --- |
| Super+Return | a terminal (`$TERMINAL`, or foot) |
| Super+d | the launcher (fuzzel, or wofi) |
| Super+q | close the window |
| Super+j, Super+k | focus the next, the one before |
| Super+Shift+j, Super+Shift+k | swap with the next, the one before |
| Super+Shift+Return | make the window the master |
| Super+h, Super+l | a narrower, a wider master |
| Super+f | fullscreen |
| Super+space | floating, or tiled again |
| Super+1 … Super+9 | go to a workspace |
| Super+Shift+1 … 9 | move the window there |
| Super+Shift+c | run the settings again |
| Super+Shift+e | quit |

New windows open as the master, on the left; the rest stack on the right.
Windows that ask to float (dialogs) float.

Bars, launchers and backgrounds work as in Sway (layer-shell): Waybar keeps
its room at the edge and windows tile in the rest, a fullscreen window
covers the bar, and a launcher (fuzzel, wofi) has the keyboard while it's
open. Waybar's `sway/…` modules ask Sway itself, so they show nothing here;
the rest (clock, battery, network, sound, tray) work.

## Settings

Cabpatch's settings are a Cabby program, `~/.config/cabpatch/config.cby`,
which it runs once it has started. The first start writes one to change:

```
use local cabpatch

int main {
	cabpatch.gap 8
	cabpatch.border 2
	cabpatch.ratio 0.55
	cabpatch.color "focused", "#5c9eeb"
	cabpatch.bind "Super+b", "spawn firefox"
	cabpatch.unbind "Super+space"
	cabpatch.spawn "waybar"
	return 0
}
```

Super+Shift+c (or `cabpatch msg reload`) runs it again: the usual keys come
back first, then yours. Because it's a program, a setting can depend on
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
```

The commands are `spawn`, `close`, `focus next|prev`, `swap next|prev`,
`master`, `workspace N`, `move N`, `fullscreen`, `float`, `ratio N` or
`ratio ±N`, `gap N`, `border N`, `color background|border|focused #rrggbb`,
`bind KEYS COMMAND`, `unbind KEYS`, `keys`, `reload`, `windows`, `layers`
(the bars and launchers on show), `workspaces`, `version` and `exit`.
They go through a socket, `$XDG_RUNTIME_DIR/cabpatch.wayland-N.sock`.

## Tests

`make test` starts Cabpatch with no screen (wlroots' headless backend),
opens two foot terminals in it, and checks the tiling, focus, workspaces,
fullscreen, the settings script, Waybar and fuzzel through `cabpatch msg`.
GitHub runs it on Arch, Debian 13 and Debian's next for every change.

## Still to come

Several screens, and animations.
