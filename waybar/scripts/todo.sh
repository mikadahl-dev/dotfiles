#!/bin/bash

# Nur offene Aufgaben (optional auch mit ✓)
grep '^\[ \]' ~/.config/waybar/todo.txt | head -n 5 | sed 's/\[ \]/❏/' | sed 's/\[✓\]/✔/'
