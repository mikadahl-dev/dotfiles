#!/usr/bin/env bash
# Hilfsbefehle für die Systemzentrale (Datum, Schalter).
set -euo pipefail

eww_bin="$(command -v eww || true)"

upd() { [[ -n "$eww_bin" ]] && "$eww_bin" update "$@" >/dev/null 2>&1 || true; }

case "${1:-}" in
  date)
    days=(So Mo Di Mi Do Fr Sa)
    months=(Jan Feb Mär Apr Mai Jun Jul Aug Sep Okt Nov Dez)
    read -r dow dom mon < <(date '+%w %-d %-m')
    printf '%s, %s. %s\n' "${days[$dow]}" "$dom" "${months[$((mon - 1))]}"
    ;;

  temp)
    # Erster Messwert der CPU-Zeile (nicht die high/crit-Grenzen).
    sensors 2>/dev/null | awk '/Package id 0|Tctl|Tdie/ {
      if (match($0, /\+[0-9.]+/)) { printf "%.0f\n", substr($0, RSTART + 1, RLENGTH - 1); found = 1; exit }
    } END { if (!found) print "n/a" }'
    ;;

  toggle)
    case "${2:-}" in
      wifi)
        if [[ "$(LC_ALL=C nmcli radio wifi 2>/dev/null)" == "enabled" ]]; then
          nmcli radio wifi off && upd wifi_on=disabled
        else
          nmcli radio wifi on && upd wifi_on=enabled
        fi
        ;;
      bt)
        if bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; then
          bluetoothctl power off >/dev/null && upd bt_on=off
        else
          bluetoothctl power on >/dev/null && upd bt_on=on
        fi
        ;;
      dnd)
        swaync-client -d -sw >/dev/null 2>&1 || true
        upd dnd_on="$(swaync-client -D 2>/dev/null || echo false)"
        ;;
      *) exit 1 ;;
    esac
    ;;

  *)
    echo "unknown subcommand: ${1:-<empty>}" >&2
    exit 1
    ;;
esac
