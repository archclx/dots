#!/bin/bash
set -eo pipefail
umask 077
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
work=$(mktemp -d "${XDG_RUNTIME_DIR:?}/screenshot.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT

grimblast --freeze save area "$work/capture.png"
[[ -s "$work/capture.png" ]] || exit 0
swappy -f "$work/capture.png" -o "$work/edited.png"
[[ -s "$work/edited.png" ]] || exit 0

format=$(printf 'png\nwebp\njpg\n' | rofi -dmenu -no-custom -p 'Save final as:') || format=png
file="$dir/$(date +%Y%m%d_%H%M%S).$format"
case "$format" in
    png)  cp "$work/edited.png" "$file" ;;
    webp) cwebp -q 80 "$work/edited.png" -o "$file" ;;
    jpg)  magick "$work/edited.png" "$file" ;;
    *)    exit 1 ;;
esac
wl-copy < "$file"
notify-send "Screenshot" "Saved as $format and copied to clipboard" -i "$file"
