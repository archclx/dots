#!/bin/bash
set -eo pipefail
region=$(slurp) || exit 0
grim -g "$region" - | tesseract stdin stdout -l eng | wl-copy
notify-send "OCR Complete" "Text copied to clipboard"
