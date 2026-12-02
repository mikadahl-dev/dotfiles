#!/usr/bin/env bash
set -euo pipefail

human_rate() {
  local bytes="${1:-0}"

  if (( bytes >= 1048576 )); then
    awk -v n="$bytes" 'BEGIN {printf "%.1f MiB/s", n / 1048576}'
  else
    awk -v n="$bytes" 'BEGIN {printf "%.0f KiB/s", n / 1024}'
  fi
}

case "${1:-}" in
  netspeed)
    iface="$(ip route 2>/dev/null | awk '/^default/{print $5; exit}')"

    if [[ -z "$iface" ]]; then
      echo "↓ 0 KiB/s  ↑ 0 KiB/s"
      exit 0
    fi

    read -r r1 t1 < <(awk -v i="$iface" '$1 == i ":" {print $2, $10}' /proc/net/dev)
    sleep 1
    read -r r2 t2 < <(awk -v i="$iface" '$1 == i ":" {print $2, $10}' /proc/net/dev)

    r1="${r1:-0}"; r2="${r2:-0}"; t1="${t1:-0}"; t2="${t2:-0}"
    printf '↓ %s  ↑ %s\n' "$(human_rate "$((r2-r1))")" "$(human_rate "$((t2-t1))")"
    ;;

  cpu)
    read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < /proc/stat
    total1=$((u1+n1+s1+i1+w1+q1+sq1+st1))
    idle1=$((i1+w1))

    sleep 0.20

    read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < /proc/stat
    total2=$((u2+n2+s2+i2+w2+q2+sq2+st2))
    idle2=$((i2+w2))

    delta_total=$((total2-total1))
    delta_idle=$((idle2-idle1))

    if (( delta_total <= 0 )); then
      echo 0
    else
      echo $(((100 * (delta_total-delta_idle) + delta_total/2) / delta_total))
    fi
    ;;

  ram-percent)
    free -b | awk '/^Mem:/ {printf "%.0f\n", ($3 / $2) * 100}'
    ;;

  ram-text)
    free -b | awk '/^Mem:/ {printf "%.1fG/%.0fG\n", $3 / 1073741824, $2 / 1073741824}'
    ;;

  disk-percent)
    df -P / | awk 'NR == 2 {gsub(/%/, "", $5); print $5}'
    ;;

  disk-text)
    df -B1 / | awk 'NR == 2 {printf "%.0fG/%.0fG\n", $3 / 1073741824, $2 / 1073741824}'
    ;;

  dnd)
    if [[ "${2:-false}" == "true" ]]; then
      makoctl set-mode do-not-disturb 2>/dev/null || notify-send "DND enabled"
    else
      makoctl set-mode default 2>/dev/null || notify-send "DND disabled"
    fi
    ;;

  *)
    echo "unknown subcommand: ${1:-<empty>}" >&2
    exit 1
    ;;
esac
