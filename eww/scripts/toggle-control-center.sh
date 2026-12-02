#!/usr/bin/env bash
set -euo pipefail

eww_bin="$(command -v eww)"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"

bind_file="$config_home/niri/hud-binds.kdl"
self="$config_home/eww/scripts/toggle-control-center.sh"
power_script="$config_home/eww/scripts/power.sh"

atomic_write() {
    local tmp

    mkdir -p "$(dirname "$bind_file")"
    tmp="$(mktemp "${bind_file}.XXXXXX")"

    cat > "$tmp"
    mv "$tmp" "$bind_file"
}

enable_hud_keys() {
    atomic_write <<EOF_BINDS
binds {
    1 repeat=false { spawn "$power_script" "lock"; }
    2 repeat=false { spawn "$power_script" "suspend"; }
    3 repeat=false { spawn "$power_script" "reboot"; }
    4 repeat=false { spawn "$power_script" "poweroff"; }

    Escape repeat=false {
        spawn "$self" "--back";
    }
}
EOF_BINDS
}

disable_hud_keys() {
    atomic_write <<'EOF_BINDS'
// HUD inactive
EOF_BINDS
}

is_open() {
    "$eww_bin" active-windows 2>/dev/null |
        grep -q "control-center"
}

close_hud() {
    disable_hud_keys

    "$eww_bin" update power_sel="" >/dev/null 2>&1 || true
    "$eww_bin" close control-center >/dev/null 2>&1 || true
}

go_back() {
    local current

    local selected

    # Erst eine angewählte Energie-Aktion zurücknehmen, sonst schließen.
    selected="$("$eww_bin" get power_sel 2>/dev/null || true)"

    if [[ -n "$selected" ]]; then
        "$power_script" clear
    else
        close_hud
    fi
}

open_hud() {
    enable_hud_keys

    "$eww_bin" update power_sel="" >/dev/null 2>&1 || true
    "$eww_bin" open control-center
}

case "${1:-}" in
    --close)
        close_hud
        ;;

    --back)
        go_back
        ;;

    *)
        if is_open; then
            close_hud
        else
            open_hud
        fi
        ;;
esac
