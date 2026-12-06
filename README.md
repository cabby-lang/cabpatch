# Cabpatch

A tiling window manager for Wayland, written in
[Cabby](https://github.com/cabby-lang/cabby): light and quick, with simple
animations, and everything a tiling window manager needs (tiling,
workspaces, floating windows, fullscreen, several screens, keys of your
own). Its settings, its widgets and its scripts are Cabby too.

It's written in Cabby all the way down to wlroots, the library Sway is
built on, with no C of its own.

## Building

You need Cabby 1.81.0 or newer, clang, pkg-config, and wlroots 0.20 (or
0.19) with Wayland, wayland-protocols and xkbcommon. On Arch:

```
sudo pacman -S wlroots0.20 wayland wayland-protocols libxkbcommon clang
make
```

`make` first writes `bindings/wlroots.hby`: the parts of wlroots, Wayland
and xkbcommon that Cabpatch uses, as Cabby declarations, made by
`cabby bind` from the headers on your computer and each place and size
checked by clang. Then it compiles `cabpatch`.

## Running

From a text console (not inside another desktop):

```
./cabpatch
./cabpatch -s "waybar"      # with a command to run once it has started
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
| Super+Shift+e | quit |

New windows open as the master, on the left; the rest stack on the right.
Windows that ask to float (dialogs) float.

## Commands

Everything the keys do, and more, can be sent from a script or a terminal
while Cabpatch runs:

```
cabpatch msg spawn firefox
cabpatch msg workspace 3
cabpatch msg ratio +0.05
cabpatch msg gap 12
cabpatch msg bind Super+b spawn firefox
cabpatch msg windows        # one line a window: app, workspace, x y width height
```

The commands are `spawn`, `close`, `focus next|prev`, `swap next|prev`,
`master`, `workspace N`, `move N`, `fullscreen`, `float`, `ratio ±N`,
`gap N`, `bind KEYS COMMAND`, `windows`, `workspaces`, `version` and `exit`.
They go through a socket, `$XDG_RUNTIME_DIR/cabpatch.wayland-N.sock`.

## Tests

`make test` starts Cabpatch with no screen (wlroots' headless backend),
opens two foot terminals in it, and checks the tiling, focus, workspaces
and fullscreen through `cabpatch msg`. GitHub runs it on Arch for every
change.

## Still to come

A settings script run at start, bars (layer-shell, for Waybar), several
screens, and animations.
