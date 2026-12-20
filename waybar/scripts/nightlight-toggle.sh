#!/usr/bin/env bash

set -u

NIGHT_TEMP="${NIGHTLIGHT_TEMP:-4000}"
DAY_TEMP="${DAYLIGHT_TEMP:-6500}"
WAYBAR_SIGNAL="${WAYBAR_NIGHTLIGHT_SIGNAL:-8}"
STATE_FILE="${XDG_RUNTIME_DIR:?}/waybar-nightlight.state"
LOG_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/waybar-nightlight.log"
SHADER_FILE="${HOME}/.config/hypr/shaders/waybar-nightlight.glsl"

mkdir -p "$(dirname "$LOG_FILE")"

ts() {
    date '+%Y-%m-%d %H:%M:%S'
}

log() {
    printf '[%s] %s\n' "$(ts)" "$*" >>"$LOG_FILE"
}

is_running() {
    pgrep -x "$1" >/dev/null 2>&1
}

has_cmd() {
    command -v "$1" >/dev/null 2>&1
}

signal_waybar() {
    pkill -x -RTMIN+"$WAYBAR_SIGNAL" waybar 2>/dev/null || true
}

clear_hypr_stale_errors() {
    if has_cmd hyprctl; then
        hyprctl seterror disable >/dev/null 2>&1 || true
        hyprctl dismissnotify >/dev/null 2>&1 || true
    fi
}

any_process_backend_running() {
    is_running hyprsunset || is_running wlsunset || is_running gammastep || is_running redshift
}

stop_process_backends() {
    pkill -x hyprsunset 2>/dev/null || true
    pkill -x wlsunset 2>/dev/null || true
    pkill -x gammastep 2>/dev/null || true
    pkill -x redshift 2>/dev/null || true
}

get_hypr_shader() {
    hyprctl getoption decoration:screen_shader 2>/dev/null | awk -F': ' '/^str: /{print $2; exit}'
}

hypr_shader_is_empty() {
    local shader
    shader="$(get_hypr_shader)"
    [[ -z "$shader" || "$shader" == "[[EMPTY]]" || "$shader" == "[[Empty]]" ]]
}

our_hypr_shader_active() {
    local shader
    shader="$(get_hypr_shader)"
    [[ "$shader" == "$SHADER_FILE" ]]
}

can_use_hypr_shader() {
    has_cmd hyprctl && hyprctl -j monitors >/dev/null 2>&1
}

write_state() {
    local backend="$1"
    local prev_shader="${2:-}"
    printf 'backend=%s\n' "$backend" >"$STATE_FILE"
    printf 'prev_shader=%s\n' "$prev_shader" >>"$STATE_FILE"
}

read_state_value() {
    local key="$1"
    [[ -f "$STATE_FILE" ]] || return 1
    awk -F= -v key="$key" '$1==key {sub(/^[^=]*=/, "", $0); print; exit}' "$STATE_FILE"
}

state_backend_is_hypr_shader() {
    [[ "$(read_state_value backend 2>/dev/null || true)" == "hypr_shader" ]]
}

ensure_shader_file() {
    mkdir -p "$(dirname "$SHADER_FILE")"
    cat >"$SHADER_FILE" <<'SHADER'
#version 300 es
precision mediump float;

in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec4 pixColor = texture(tex, v_texcoord);
    vec3 warm = vec3(
        pixColor.r * 1.02,
        pixColor.g * 0.94,
        pixColor.b * 0.78
    );
    fragColor = vec4(clamp(warm, 0.0, 1.0), pixColor.a);
}
SHADER
}

enable_hypr_shader() {
    local current_shader=""
    current_shader="$(get_hypr_shader)"

    ensure_shader_file

    if [[ "$current_shader" != "[[EMPTY]]" && "$current_shader" != "[[Empty]]" && "$current_shader" != "$SHADER_FILE" ]]; then
        write_state "hypr_shader" "$current_shader"
    else
        write_state "hypr_shader" ""
    fi

    local result
    result="$(hyprctl keyword decoration:screen_shader "$SHADER_FILE" 2>&1)"
    log "enable_hypr_shader: $result"
    [[ "$result" == "ok" ]]
}

disable_hypr_shader() {
    local prev_shader=""
    prev_shader="$(read_state_value prev_shader 2>/dev/null || true)"

    local target="[[EMPTY]]"
    if [[ -n "$prev_shader" ]]; then
        target="$prev_shader"
    fi

    local result
    result="$(hyprctl keyword decoration:screen_shader "$target" 2>&1)"
    log "disable_hypr_shader: $result"
    [[ "$result" == "ok" ]]
}

start_process_backend() {
    if has_cmd hyprsunset; then
        nohup hyprsunset --temperature "$NIGHT_TEMP" >/dev/null 2>&1 &
        write_state "hyprsunset" ""
        return 0
    fi

    if has_cmd wlsunset; then
        nohup wlsunset -t "$NIGHT_TEMP" -T "$DAY_TEMP" >"$LOG_FILE" 2>&1 &
        write_state "wlsunset" ""
        return 0
    fi

    if has_cmd gammastep; then
        nohup gammastep -O "$NIGHT_TEMP" >/dev/null 2>&1 &
        write_state "gammastep" ""
        return 0
    fi

    if has_cmd redshift; then
        nohup redshift -O "$NIGHT_TEMP" >/dev/null 2>&1 &
        write_state "redshift" ""
        return 0
    fi

    return 1
}

if our_hypr_shader_active; then
    disable_hypr_shader || true
    stop_process_backends
    clear_hypr_stale_errors
    signal_waybar
    exit 0
fi

if any_process_backend_running; then
    stop_process_backends
    if can_use_hypr_shader && ( our_hypr_shader_active || state_backend_is_hypr_shader ); then
        disable_hypr_shader || true
    fi
    clear_hypr_stale_errors
    signal_waybar
    exit 0
fi

if can_use_hypr_shader; then
    if enable_hypr_shader; then
        stop_process_backends
        clear_hypr_stale_errors
        signal_waybar
        exit 0
    fi
fi

start_process_backend || log "No supported nightlight backend is available"
clear_hypr_stale_errors
signal_waybar
