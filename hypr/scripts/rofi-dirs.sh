#!/bin/bash
# rofi script mode - pure input, no dropdown list

if [[ -n "$1" ]]; then
    # user submitted something
    input="${1,,}"
    case "$input" in
        download|downloads|dl) coproc (thunar "$HOME/Downloads" &) ;;
        desktop|ds) coproc (thunar "$HOME/Desktop" &) ;;
        \~*)
            dir="${1/#\~/$HOME}"
            [[ -d "$dir" ]] && coproc (thunar "$dir" &) ;;
        /*)
            [[ -d "$1" ]] && coproc (thunar "$1" &) ;;
    esac
fi
# output nothing = no dropdown list
