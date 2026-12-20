#!/bin/bash
# open thunar at active terminal's current directory

active_pid=$(hyprctl activewindow -j | jq -r '.pid // empty')

if [ -n "$active_pid" ]; then
    shell_pid=$(pgrep -P "$active_pid" -n 2>/dev/null)

    if [ -n "$shell_pid" ]; then
        cwd=$(readlink -e /proc/"$shell_pid"/cwd 2>/dev/null)
    else
        cwd=$(readlink -e /proc/"$active_pid"/cwd 2>/dev/null)
    fi
fi

if [ -n "$cwd" ] && [ -d "$cwd" ]; then
    thunar "$cwd" &
else
    thunar "$HOME" &
fi
