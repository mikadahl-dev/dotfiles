#!/usr/bin/env bash

EWW="$HOME/.local/bin/eww"
CONFIG="$HOME/.config/eww"
LOG="/tmp/eww-overview-toggle.log"

{
    echo "=== $(date) ==="

    if ! "$EWW" --config "$CONFIG" ping >/dev/null 2>&1; then
        "$EWW" --config "$CONFIG" daemon
        sleep 0.4
    fi

    if "$EWW" --config "$CONFIG" active-windows 2>/dev/null |
        grep -qE '(^|[[:space:]:])overview([[:space:]:]|$)'; then
        echo "close overview"
        "$EWW" --config "$CONFIG" close overview
    else
        echo "open overview"
        "$EWW" --config "$CONFIG" open overview
    fi
} >> "$LOG" 2>&1
