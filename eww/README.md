# eww HUD panel (experimental)

A centred, single-panel control center for niri, built with eww. It is a sketch, not a finished configuration. Toggle it with `Mod+P` (see `niri/config.kdl`); `Mod+Escape` closes it.

## Layout

- `eww.yuck`: data sources (`defpoll`) and the `control-center` window. Includes `menu.yuck`.
- `menu.yuck`: the panel itself. Header with uptime, clock and date; cards for system meters (CPU, memory, root disk), audio and display sliders, network status with Wi-Fi, Bluetooth and do-not-disturb toggles, and weather; a power card with lock, suspend, reboot and power-off.
- `eww.css`: the stylesheet eww loads.
- `menu.scss`: SCSS styling, not loaded as is. eww only reads `eww.scss` or `eww.css` next to the config.
- `mensu.yuck`: an earlier multi-zone layout (centre hub with four directional rails). It is not included by `eww.yuck`, and it refers to a `scripts/navigate.sh` that does not exist.
- `scripts/data.sh`: CPU, memory, disk and network-speed values.
- `scripts/hud.sh`: date string, CPU temperature, Wi-Fi, Bluetooth and do-not-disturb toggles.
- `scripts/power.sh`: power actions with two-step confirmation (the first press selects an action, the same key again runs it).
- `scripts/toggle-control-center.sh`: opens and closes the window and writes `niri/hud-binds.kdl` with the temporary keys `1` to `4` and `Escape` while the panel is open. That file is not tracked.

## Dependencies

`eww`, `nmcli`, `bluetoothctl`, `brightnessctl`, `wpctl`, `curl`, `sensors`, `swaync-client`, `hyprlock` (lock action), `systemctl`. The weather card queries wttr.in.

## Known limitation

GTK has no CSS `transform`, so a panel that slides between zones cannot be built with eww. This config therefore uses one static panel instead of switching between zone boxes.

## Not wired up

- There is no scroll or direction handling; key handling is limited to the temporary niri binds written by `toggle-control-center.sh`.
- `scripts/data.sh dnd` calls `makoctl`, which this setup does not use; the panel toggles do-not-disturb through `swaync-client` in `scripts/hud.sh`.
