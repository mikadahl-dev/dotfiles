# dotfiles

Wayland desktop configuration for a laptop running the niri scrolling compositor, with Waybar, rofi, fuzzel, swaync, kitty and wallust. The own work is a keyboard-driven Quickshell overlay for system status (the "Systemzentrale"), a hand-written niri configuration, a wallust-fed colour setup for Waybar and a few small scripts. The rest is adapted from existing dotfile collections; see [Credits](#credits).

User-visible strings and code comments in the own parts are in German.

## Highlights / my own work

### Systemzentrale: a Quickshell overlay (`quickshell/systemzentrale/`)

A fullscreen status overlay for niri. It is a layer-shell window on the overlay layer with exclusive keyboard focus, a dimmed backdrop, and full mouse support. The design notes live in `quickshell/niri-systemzentrale-konzept.md` (German); the concept lists many more ideas than are implemented.

What the QML shows today (read-only; there are no switches or sliders yet):

| Page (key) | Cards |
| --- | --- |
| Overview (1) | network, clock and environment, battery, CPU, memory, disks, system |
| System (2) | CPU, memory, disks, system, hardware detection result |
| Network (3) | network, connection details |
| Power (4) | battery, power and cooling details |
| Environment (5) | clock, sun and daylight, weather |

Pages are hidden when the backend reports that the hardware or data source is missing (for example no battery or no network). Enter or a click on a card opens a detail sheet (all CPU cores, all mounted volumes, full network data, battery, system, raw hardware detection, weather). A header badge collects warnings: backend disconnected, no internet, battery low or critical, memory or disk almost full, high CPU temperature. Thresholds come from the backend's `config.json`; colour is never the only carrier of a status, each card also shows text and an icon.

Keyboard:

- `1` to `5`: jump to a page; `[` and `]`: previous or next page
- Arrow keys or `H` `J` `K` `L`: move to the geometrically nearest card
- `Tab` / `Shift+Tab`: next or previous card
- `Enter` or `Space`: open the focused card
- `R`: refresh
- `Esc`: close the detail sheet, then the overlay

Mouse: click a card to open its details, click an entry in the side rail to switch pages, click outside the content to close. Hovering a card moves the keyboard focus to it. Theme (dark or light, accent, corner radius, animations) is read from the backend configuration.

How it is started:

- `systemd/user/niri-systemzentrale.service` runs the shell permanently as a user service after `graphical-session.target`. The overlay is shown and hidden via Quickshell IPC rather than started and stopped, so it appears instantly and the backend can keep short histories for the sparklines. While hidden, the backend is told to run in a low-power mode.
- `niri/systemzentrale-binds.kdl` holds the niri key binds that call the `systemzentrale` wrapper: `Mod+Shift+S` toggles the overlay (the same bind opens and closes it), `Mod+Shift+N`, `Mod+Shift+B` and `Mod+Shift+W` jump to the network, power and environment pages.
- Under the hood the wrapper talks to the shell with `qs -c systemzentrale ipc call zentrale <toggle|open|close|section|detail|refresh|reload|status>`. On open, the overlay moves to the focused output via `niri msg --json focused-output`.

Not included in this repository (the QML and the unit refer to them):

- the wrapper `~/.local/bin/systemzentrale` (the unit calls it with `run` and `reload`, the binds with `toggle` and `section <name>`);
- the Python backend, a module named `szd` that the shell starts from `~/.local/share/niri-systemzentrale/backend` (it exchanges JSON lines over stdin and stdout and, according to the unit file, reads its values from `/proc` and `/sys`);
- the `README.md` that the unit's `Documentation=` line points to.

Without these the QML starts but shows "Backend getrennt" and no data. The QML defines the message protocol (see `quickshell/systemzentrale/Services/Backend.qml`), so a compatible backend can be written against it.

### niri configuration (`niri/`)

`niri/config.kdl` starts from niri's default configuration and changes it for a single-laptop setup: 16 px gaps, transparent layout background, rounded window corners, 1 px orange border instead of the focus ring, focus follows mouse, kitty/fuzzel/thunar/firefox binds, `hyprlock` as screen locker, a cliphist picker through fuzzel, wpctl, playerctl and brightnessctl media and brightness keys, blur behind the fuzzel layer, and autostart of `waypaper --restore` and `swaync`. `Mod+P` toggles the eww panel (see below). Some entries are personal and should be adapted: an autostart line serving a local start page from `~/startseite`, and the `~/.local/bin/fuzzel` wrapper, neither of which is included.

`config.kdl` includes `hud-binds.kdl`. That file is written at runtime by `eww/scripts/toggle-control-center.sh` and is therefore not in the repository; create an empty one before the first start (see Installation). The Systemzentrale binds are not included by `config.kdl`; add `include "systemzentrale-binds.kdl"` yourself.

### Colour system: Nocturne tokens and wallust for Waybar

- `waybar/style-prewal.css` is a Waybar theme built on "Nocturne" design tokens (dark blue-grey ground, single accent, 8 px radii), inlined as `@define-color` values because GTK CSS has no `var()`.
- `waybar/colors-waybar.css` is a wallust template that maps the same token names (`bg`, `surface`, `text`, `accent`, `accent-soft`, `border`, ...) onto wallust colours, so a theme can import the tokens and follow the wallpaper. It is not registered in `wallust/wallust.toml`; add a template entry pointing at it if you want to use it.
- `wallust/wallust.toml` and `wallust/templates/` render wallust palettes for cava, Hyprland (used by hyprlock), rofi, Waybar and kitty. `waybar/wallust/colors-waybar.css` is a sample of the rendered Waybar colours. The kitty output (`01-Wallust.conf`) is not included by `kitty/kitty.conf`, which uses the static `3024_Night` theme.
- The Waybar setup that is actually active is `waybar/config` plus `waybar/style.css`: a minimal top bar (niri workspaces and window title, clock, CPU, temperature, memory, network, battery, and a drawer with a colour picker and a power-save toggle). Its palette is hard-coded; `fuzzel/fuzzel.ini` reuses the same colours. `waybar/stylebasic-pywal.css` and `waybar/waybar-glass-style.css` are pywal-based variants.

### eww HUD sketch (`eww/`, experimental)

A centred control panel for niri: CPU, memory and root-disk meters, volume and brightness sliders, network status with Wi-Fi, Bluetooth and do-not-disturb toggles, weather (queried from wttr.in with curl), and lock, suspend, reboot and power-off buttons with a two-step confirmation. It is an early experiment; `niri/config.kdl` still binds it to `Mod+P`. See `eww/README.md` for the file layout and known limits.

### Own scripts

- `waybar/scripts/colorpicker.py` and `colorpicker.sh`: transparent layer-shell overlay (GTK 3 with gtk-layer-shell) with magnifier and colour preview; a left click copies the hex value (uses `grim`, `wl-copy`, `notify-send`).
- `waybar/scripts/powersave.sh`: power-save toggle for the bar. Switches the power profile to power-saver, lowers the internal panel to the lowest refresh rate at its resolution, caps the brightness at 40 percent, turns the keyboard backlight off, and restores the saved values when switched off.
- `waybar/scripts/toggle-overview.sh`: toggles an eww window named `overview`. No such window exists in the current `eww/eww.yuck`, so this script is a leftover.
- `waybar/scripts/todo.sh`: prints open items from `~/.config/waybar/todo.txt` (the file itself is not part of the repository).
- `eww/scripts/`: `data.sh` (CPU, memory, disk, network speed), `hud.sh` (date, temperature, toggles), `power.sh` (two-step power actions), `toggle-control-center.sh` (opens and closes the panel and writes the temporary key binds).

## Structure

| Folder | Contents | Target |
| --- | --- | --- |
| `niri/` | `config.kdl`, `systemzentrale-binds.kdl` | `~/.config/niri/` |
| `quickshell/systemzentrale/` | Quickshell config of the overlay (`shell.qml`, `Services/`, `Pages/`, `Ui/`, `Config/`) | `~/.config/quickshell/systemzentrale/` |
| `quickshell/niri-systemzentrale-konzept.md` | Concept and planning notes (German) | documentation only |
| `systemd/user/` | `niri-systemzentrale.service`, `hyprlock.service` | `~/.config/systemd/user/` |
| `waybar/` | `config`, `style.css`, module files, presets in `configs/` and `style/`, `icons/`, `scripts/`, `wallust/` | `~/.config/waybar/` |
| `wallust/` | `wallust.toml` and colour templates | `~/.config/wallust/` |
| `eww/` | experimental HUD panel and scripts | `~/.config/eww/` |
| `rofi/` | rofi configs and 20 themes in `themes/` | `~/.config/rofi/` |
| `swaync/` | notification centre config, styles, icons | `~/.config/swaync/` |
| `kitty/` | `kitty.conf` and one theme | `~/.config/kitty/` |
| `fuzzel/` | `fuzzel.ini` | `~/.config/fuzzel/` |
| `hypr/` | `hyprlock.conf`, `hypridle.conf` only; Hyprland itself is not used here | `~/.config/hypr/` |

`waybar/configs/` (35 layouts) and `waybar/style/` (50 styles) are presets taken from other collections; they are not what is currently active. Many of them, as well as `swaync/config.json` and `hypr/hyprlock.conf`, call helper scripts under `~/.config/hypr/scripts/`, which are not included.

## Installation

There is no install script. Copy or link what you want.

Dependencies that the files actually use:

- compositor and shell: `niri`, `quickshell` (`qs`), `waybar`, `swaync` (`swaync-client`), `eww`, `hyprlock`, `hypridle`
- launchers and terminal: `rofi`, `fuzzel`, `kitty`, `waypaper`, `cliphist`, `wl-clipboard`
- colours: `wallust`, optionally `cava`
- audio, brightness, network and power: `wpctl` (PipeWire and WirePlumber), `playerctl`, `brightnessctl`, `nmcli` (NetworkManager), `bluetoothctl`, `powerprofilesctl`, `sensors` (lm-sensors), `curl`, `jq`
- colour picker: Python 3 with PyGObject, GTK 3, gtk-layer-shell and pycairo, plus `grim` and `notify-send`
- fonts: FantasqueSansM Nerd Font Mono, JetBrainsMono Nerd Font, Ubuntu Sans, Inter

The backend of the Systemzentrale additionally needs Python 3 and the missing pieces listed above.

Back up your existing configuration first, then link the folders:

```sh
cp -a ~/.config ~/.config.backup-$(date +%F)

git clone <this-repo-url> ~/dotfiles
cd ~/dotfiles

for d in niri waybar wallust eww rofi swaync kitty fuzzel; do
    [ -e ~/.config/$d ] && mv ~/.config/$d ~/.config/$d.old
    ln -s "$PWD/$d" ~/.config/$d
done

# Quickshell overlay (QML only, see "Not included" above)
mkdir -p ~/.config/quickshell
ln -s "$PWD/quickshell/systemzentrale" ~/.config/quickshell/systemzentrale

# niri expects this file to exist; eww rewrites it at runtime
touch niri/hud-binds.kdl
# then add: include "systemzentrale-binds.kdl"  to niri/config.kdl
```

User units (only after the wrapper and backend exist for the first one):

```sh
mkdir -p ~/.config/systemd/user
ln -s "$PWD/systemd/user/niri-systemzentrale.service" ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now niri-systemzentrale.service
```

`hyprlock.service` starts hyprlock at login with `Restart=always`; read it before enabling it. `hypr/` is only needed for the lock screen and idle handling; copy those two files (`hyprlock.conf` sources a wallust colour file at `~/.config/hypr/wallust/wallust-hyprland.conf`, which wallust creates) and leave the rest of your Hyprland setup, if any, alone.

## Credits

The base of this repository is [JaKooLit/Hyprland-Dots](https://github.com/JaKooLit/Hyprland-Dots): the Waybar module files, presets and styles, rofi configs and themes, swaync icons and styles, the wallust setup, the hyprlock/hypridle configs and the kitty settings come from it, adapted to niri and my hardware. Files that carry an author header from upstream credit these people:

- [adi1090x/rofi](https://github.com/adi1090x/rofi): original rofi theme designs
- [Krautt](https://github.com/Krautt): Waybar presets and styles (Golden Noir, Purpl, Crimson, Simple Pink, Crystal Clear, Gardenia, Chrysanthemum, Peony, Camellia)
- [SherLock707](https://github.com/SherLock707): hyprlock and hypridle configuration
- [newmanls](https://github.com/newmanls): rofi Win11 list themes
- [lonerOrz](https://github.com/lonerOrz): rofi themes `KooL_LonerOrZ` and `KooL_style-9`
- [mxkrsv](https://github.com/mxkrsv): Waybar Arrow preset and style
- [DevNChill](https://github.com/DevNChill): Waybar Everforest preset and style
- [TomekBobrowicz](https://github.com/TomekBobrowicz): Waybar Half-Moon style
- [prateekshukla1108](https://github.com/prateekshukla1108): Waybar Chroma Tally V2 style
- [CelestiaKai](https://github.com/CelestiaKai): Waybar Mauve style
- [0xl30](https://github.com/0xl30): Waybar RGB Bordered style
- [JosephArmas](https://github.com/JosephArmas): rofi calculator config
- [arkboix/dotfiles](https://github.com/arkboix/dotfiles): rofi solarized theme

Some preset names refer to well-known colour schemes (Catppuccin, Rose Pine, Everforest, ML4W); those files carry no further author header here.

## License

This repository is licensed under the GNU General Public License v3.0; see [LICENSE](LICENSE). Large parts are derived from GPL-3.0 projects (JaKooLit/Hyprland-Dots and adi1090x/rofi, among others), so derivative work has to be distributed under the same terms. My own parts (Systemzentrale, niri configuration, eww sketch, scripts) are released under the same license for consistency.
