#!/usr/bin/env bash

set -u

STATE_FILE="${XDG_RUNTIME_DIR:?}/waybar-nightlight.state"
LOG_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/waybar-nightlight.log"
SHADER_FILE="${HOME}/.config/hypr/shaders/waybar-nightlight.glsl"

is_running() {
    pgrep -x "$1" >/dev/null 2>&1
}

has_cmd() {
    command -v "$1" >/dev/null 2>&1
}

get_hypr_shader() {
    hyprctl getoption decoration:screen_shader 2>/dev/null | awk -F': ' '/^str: /{print $2; exit}'
}

read_state_backend() {
    [[ -f "$STATE_FILE" ]] || return 1
    awk -F= '$1=="backend" {sub(/^[^=]*=/, "", $0); print; exit}' "$STATE_FILE"
}

if has_cmd hyprctl; then
    shader="$(get_hypr_shader)"
    if [[ "$shader" == "$SHADER_FILE" ]]; then
        printf '{"text":"🌙","tooltip":"Night light ON (hypr shader)","class":"on"}\n'
        exit 0
    fi
fi

for backend in hyprsunset wlsunset gammastep redshift; do
    if is_running "$backend"; then
        printf '{"text":"🌙","tooltip":"Night light ON (%s)","class":"on"}\n' "$backend"
        exit 0
    fi
done

if has_cmd hyprctl || has_cmd hyprsunset || has_cmd wlsunset || has_cmd gammastep || has_cmd redshift; then
    backend_hint="$(read_state_backend 2>/dev/null || true)"
    if [[ "$backend_hint" == "wlsunset" ]] && [[ -f "$LOG_FILE" ]] && tail -n 20 "$LOG_FILE" | grep -q "gamma control of output"; then
        printf '{"text":"⚠","tooltip":"Night light backend failed on monitor gamma control","class":"unavailable"}\n'
    else
        printf '{"text":"☀️","tooltip":"Night light OFF","class":"off"}\n'
    fi
else
    printf '{"text":"⚠","tooltip":"Night light backend missing","class":"unavailable"}\n'
fi
