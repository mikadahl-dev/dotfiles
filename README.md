# dotfiles

My Wayland setup: [niri](https://github.com/YaLTeR/niri) with Waybar, rofi, fuzzel, swaync, kitty, wallust, eww and a Quickshell overlay.

## Contents

| Folder | Target |
|---|---|
| `niri/` | `~/.config/niri/` |
| `waybar/` | `~/.config/waybar/` |
| `rofi/` | `~/.config/rofi/` |
| `fuzzel/` | `~/.config/fuzzel/` |
| `swaync/` | `~/.config/swaync/` |
| `kitty/` | `~/.config/kitty/` |
| `wallust/` | `~/.config/wallust/` |
| `eww/` | `~/.config/eww/` |
| `hypr/` | `~/.config/hypr/` (hyprlock and hypridle only) |
| `quickshell/systemzentrale/` | `~/.config/quickshell/systemzentrale/` |
| `systemd/user/` | `~/.config/systemd/user/` |

## Dependencies

niri, waybar, rofi, fuzzel, swaync, kitty, wallust, eww, quickshell, hyprlock, hypridle, waypaper, cliphist, wl-clipboard, grim, libnotify, brightnessctl, playerctl, wireplumber, NetworkManager, bluez, power-profiles-daemon, lm-sensors, jq, curl.

Fonts: JetBrainsMono Nerd Font, FantasqueSansM Nerd Font Mono, Ubuntu Sans.

## Install

```sh
git clone https://github.com/mikadahl-dev/dotfiles ~/dotfiles
cd ~/dotfiles

for d in niri waybar rofi fuzzel swaync kitty wallust eww hypr; do
    [ -e ~/.config/$d ] && mv ~/.config/$d ~/.config/$d.bak
    ln -s "$PWD/$d" ~/.config/$d
done

mkdir -p ~/.config/quickshell
ln -s "$PWD/quickshell/systemzentrale" ~/.config/quickshell/systemzentrale

# niri includes this file; the eww panel rewrites it at runtime
touch niri/hud-binds.kdl
```

Existing configs are moved to `*.bak`. Log out and back in to niri afterwards.

## Limitations

- The Quickshell overlay needs a backend and a wrapper script that are not in this repo; without them it shows no data.
- The presets in `waybar/configs/` and `waybar/style/` call scripts from `~/.config/hypr/scripts/` (JaKooLit/Hyprland-Dots), which are not included. The default bar (`waybar/config`, `waybar/style.css`) does not need them.
- `eww/` is unfinished.

## Credits

Based on [JaKooLit/Hyprland-Dots](https://github.com/JaKooLit/Hyprland-Dots). Other authors are credited in the headers of their files.

## License

GPL-3.0, see [LICENSE](LICENSE).
