#!/usr/bin/env bash
# Energiesparmodus für Waybar (Niri, Laptop)
#
#   powersave.sh status   -> JSON für Waybar
#   powersave.sh toggle   -> an/aus umschalten
#   powersave.sh on|off
#
# Maßnahmen (alles ohne sudo, alles wird beim Ausschalten zurückgesetzt):
#   1. power-profiles-daemon -> "power-saver"
#      (intel_pstate EPP = power, platform_profile = low-power: CPU taktet
#       zurückhaltender, Lüfter/Firmware-Limits sparsamer)
#   2. internes Display 120 Hz -> 60 Hz (größter Einzelposten bei
#      hochauflösenden Panels, betrifft Panel + GPU)
#   3. Displayhelligkeit auf max. 40 % deckeln (nur senken, nie anheben)
#   4. Tastaturbeleuchtung aus
#
# Gespeicherte Ausgangswerte: ~/.local/state/waybar-powersave/state

set -u

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/waybar-powersave"
STATE="$STATE_DIR/state"
SIGNAL=8                 # muss zu "signal" im Waybar-Modul passen
BRIGHTNESS_CAP=40        # Prozent
KBD_DEV="asus::kbd_backlight"

current_profile() { powerprofilesctl get 2>/dev/null; }

is_on() { [ "$(current_profile)" = "power-saver" ]; }

refresh_bar() { pkill -RTMIN+"$SIGNAL" -x waybar 2>/dev/null || true; }

notify() { notify-send -a "Energiesparmodus" -i battery "$1" "$2" 2>/dev/null || true; }

# Internes Panel (eDP*) mit aktuellem und sparsamstem Modus gleicher Auflösung
# Ausgabe: "<name> <aktueller-modus> <sparmodus>"  z.B. "eDP-1 2880x1620@120.002 2880x1620@60.001"
panel_info() {
    niri msg --json outputs 2>/dev/null | jq -r '
        [.[] | select(.name | startswith("eDP")) | select(.current_mode != null)][0]
        | select(. != null)
        | .modes[.current_mode] as $cur
        | ([.modes[] | select(.width == $cur.width and .height == $cur.height
                             and .refresh_rate >= 59000)]
           | min_by(.refresh_rate)) as $low
        | def fmt: "\(.width)x\(.height)@\(.refresh_rate / 1000 | tostring)";
          "\(.name) \($cur | fmt) \($low | fmt)"'
}

status() {
    if is_on; then
        printf '{"text":"󰌪","class":"on","alt":"on","tooltip":"Energiesparmodus: AN\\nKlick: ausschalten"}\n'
    else
        printf '{"text":"󰌪","class":"off","alt":"off","tooltip":"Energiesparmodus: AUS (%s)\\nKlick: einschalten"}\n' "$(current_profile)"
    fi
}

turn_on() {
    mkdir -p "$STATE_DIR"
    local profile bright kbd panel name cur low
    profile=$(current_profile)
    bright=$(brightnessctl -c backlight g 2>/dev/null)
    kbd=$(brightnessctl -d "$KBD_DEV" g 2>/dev/null)
    panel=$(panel_info)
    read -r name cur low <<<"$panel"

    # Ausgangswerte nur sichern, wenn noch kein Sparmodus aktiv war
    if [ ! -s "$STATE" ] || [ "$profile" != "power-saver" ]; then
        {
            printf 'PROFILE=%q\n' "${profile:-balanced}"
            printf 'BRIGHT=%q\n' "$bright"
            printf 'KBD=%q\n' "$kbd"
            printf 'OUTPUT=%q\n' "$name"
            printf 'MODE=%q\n' "$cur"
        } >"$STATE"
    fi

    powerprofilesctl set power-saver

    [ -n "$name" ] && [ -n "$low" ] && [ "$low" != "$cur" ] && \
        niri msg output "$name" mode "$low" >/dev/null 2>&1

    if [ -n "$bright" ]; then
        local max cap
        max=$(brightnessctl -c backlight m)
        cap=$(( max * BRIGHTNESS_CAP / 100 ))
        [ "$bright" -gt "$cap" ] && brightnessctl -q -c backlight s "$cap"
    fi

    brightnessctl -q -d "$KBD_DEV" s 0 2>/dev/null

    refresh_bar
    notify "Energiesparmodus AN" "Profil power-saver · ${low:-Display unverändert} · Helligkeit ≤ ${BRIGHTNESS_CAP} % · Tastaturlicht aus"
}

turn_off() {
    local PROFILE=balanced BRIGHT="" KBD="" OUTPUT="" MODE=""
    # shellcheck disable=SC1090
    [ -s "$STATE" ] && . "$STATE"
    [ "$PROFILE" = "power-saver" ] && PROFILE=balanced

    powerprofilesctl set "$PROFILE"

    if [ -z "$OUTPUT" ] || [ -z "$MODE" ]; then
        # Kein gesicherter Wert (z.B. nach Neustart): bevorzugten Modus nehmen
        local name cur low
        read -r name cur low <<<"$(panel_info)"
        OUTPUT=$name
        MODE=$(niri msg --json outputs 2>/dev/null | jq -r --arg n "$name" '
            .[] | select(.name == $n) | [.modes[] | select(.is_preferred)][0]
            | select(. != null) | "\(.width)x\(.height)@\(.refresh_rate / 1000 | tostring)"')
    fi
    [ -n "$OUTPUT" ] && [ -n "$MODE" ] && niri msg output "$OUTPUT" mode "$MODE" >/dev/null 2>&1

    [ -n "$BRIGHT" ] && brightnessctl -q -c backlight s "$BRIGHT"
    [ -n "$KBD" ] && brightnessctl -q -d "$KBD_DEV" s "$KBD" 2>/dev/null

    rm -f "$STATE"
    refresh_bar
    notify "Energiesparmodus AUS" "Profil $PROFILE · Werte wiederhergestellt"
}

case "${1:-status}" in
    status) status ;;
    on)     turn_on ;;
    off)    turn_off ;;
    toggle) if is_on; then turn_off; else turn_on; fi ;;
    *)      echo "Usage: $0 {status|toggle|on|off}" >&2; exit 1 ;;
esac
