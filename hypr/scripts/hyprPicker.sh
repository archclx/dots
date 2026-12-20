#!/bin/sh
set -e
color=$(hyprpicker --format hex)
[ -n "$color" ] || exit 0
printf '%s' "$color" | wl-copy
dunstify "$color" "Copied to your clipboard!"
