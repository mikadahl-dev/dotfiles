#!/usr/bin/env bash
# Energie-Aktionen mit Zwei-Schritt-Bestätigung.
#   1. Aufruf mit <aktion>: Aktion wird angewählt (power_sel).
#   2. Erneuter Aufruf mit derselben Aktion: wird ausgeführt.
# Die Auswahl verfällt nach 5 Sekunden von selbst.
set -euo pipefail

eww_bin="$(command -v eww)"
toggle="${XDG_CONFIG_HOME:-$HOME/.config}/eww/scripts/toggle-control-center.sh"
stamp="${XDG_RUNTIME_DIR:-/tmp}/eww-power-sel"

action="${1:-}"

case "$action" in
  lock|suspend|reboot|poweroff) ;;
  clear)
    rm -f "$stamp"
    "$eww_bin" update power_sel="" >/dev/null 2>&1 || true
    exit 0
    ;;
  *) exit 1 ;;
esac

current="$("$eww_bin" get power_sel 2>/dev/null || true)"

if [[ "$current" == "$action" ]]; then
  rm -f "$stamp"
  "$toggle" --close
  case "$action" in
    lock)     setsid -f hyprlock >/dev/null 2>&1 ;;
    suspend)  systemctl suspend ;;
    reboot)   systemctl reboot ;;
    poweroff) systemctl poweroff ;;
  esac
  exit 0
fi

token="$action-$(date +%s%N)"
printf '%s' "$token" > "$stamp"
"$eww_bin" update power_sel="$action"

# Auswahl nach 5 s zurücknehmen, sofern inzwischen nichts anderes gewählt wurde.
(
  sleep 5
  if [[ "$(cat "$stamp" 2>/dev/null)" == "$token" ]]; then
    rm -f "$stamp"
    "$eww_bin" update power_sel=""
  fi
) >/dev/null 2>&1 &
disown
