#!/usr/bin/env bash
# Color Picker mit Lupe und Vorschau, siehe colorpicker.py
pgrep -f "waybar/scripts/colorpicker.py" >/dev/null && exit 0
exec ~/.config/waybar/scripts/colorpicker.py
