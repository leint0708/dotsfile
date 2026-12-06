#!/usr/bin/env bash
set -euo pipefail

ROFI_THEME="${HOME}/.config/rofi/powermenu.rasi"

DRY_RUN=0
if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=1
fi

# Toggle: close rofi if already running
if (( DRY_RUN == 0 )) && pkill -x rofi >/dev/null 2>&1; then
    exit 0
fi

# Compute current Hyprland session uptime (fallback to system uptime)
get_session_uptime() {
    local secs=""
    local hypr_pid=""
    hypr_pid="$(pgrep -xo Hyprland 2>/dev/null || true)"
    if [[ -n "$hypr_pid" ]]; then
        secs="$(ps -o etimes= -p "$hypr_pid" 2>/dev/null | tr -d '[:space:]' || true)"
    fi
    if [[ -z "$secs" || ! "$secs" =~ ^[0-9]+$ ]]; then
        secs="$(awk '{print int($1)}' /proc/uptime 2>/dev/null || echo 0)"
    fi

    local days=$(( secs / 86400 ))
    local hours=$(( (secs % 86400) / 3600 ))
    local mins=$(( (secs % 3600) / 60 ))

    if (( days > 0 )); then
        printf 'Uptime: %dd %dh %dm' "$days" "$hours" "$mins"
    elif (( hours > 0 )); then
        printf 'Uptime: %dh %dm' "$hours" "$mins"
    else
        printf 'Uptime: %dm' "$mins"
    fi
}

uptime_text="$(get_session_uptime)"

ICON_POWEROFF=""
ICON_REBOOT=""
ICON_LOCK=""
ICON_SLEEP=""
ICON_LOGOUT=""

if (( DRY_RUN == 1 )); then
    printf 'prompt: System\n'
    printf 'uptime: %s\n' "$uptime_text"
    printf 'items:  %s  %s  %s  %s  %s\n' "$ICON_POWEROFF" "$ICON_REBOOT" "$ICON_LOCK" "$ICON_SLEEP" "$ICON_LOGOUT"
    exit 0
fi

chosen="$(
    printf '%s\n%s\n%s\n%s\n%s\n' "$ICON_POWEROFF" "$ICON_REBOOT" "$ICON_LOCK" "$ICON_SLEEP" "$ICON_LOGOUT" | rofi \
        -dmenu \
        -no-custom \
        -p "System" \
        -mesg "$uptime_text" \
        -kb-move-char-back "" \
        -kb-move-char-forward "" \
        -kb-row-left "Left,h" \
        -kb-row-right "Right,l" \
        -kb-cancel "Escape,q,Control+g,Control+bracketleft,MouseSecondary" \
        -theme "$ROFI_THEME"
)" || exit 0

case "$chosen" in
    "$ICON_POWEROFF")
        systemctl poweroff
        ;;
    "$ICON_REBOOT")
        systemctl reboot
        ;;
    "$ICON_LOCK")
        sleep 0.1
        if command -v hyprlock >/dev/null 2>&1; then
            pidof hyprlock >/dev/null 2>&1 || exec hyprlock
        elif command -v swaylock >/dev/null 2>&1; then
            pidof swaylock >/dev/null 2>&1 || exec swaylock
        else
            loginctl lock-session
        fi
        ;;
    "$ICON_SLEEP")
        systemctl suspend
        ;;
    "$ICON_LOGOUT")
        if command -v hyprshutdown >/dev/null 2>&1; then
            exec hyprshutdown
        else
            hyprctl dispatch 'hl.dsp.exit()'
        fi
        ;;
esac
