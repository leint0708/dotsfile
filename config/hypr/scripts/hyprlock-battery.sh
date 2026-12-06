#!/usr/bin/env bash
# Print battery icon and percentage for Hyprlock (matches Waybar icons)
set -euo pipefail

BAT="/sys/class/power_supply/BAT0"
[[ -d "$BAT" ]] || exit 0

cap="$(cat "$BAT/capacity" 2>/dev/null || echo 0)"
status="$(cat "$BAT/status" 2>/dev/null || echo Unknown)"

if [[ "$status" == "Charging" ]]; then
    icon="󰂄"
elif [[ "$status" == "Full" ]] || (( cap >= 95 )); then
    icon="󰁹"
elif (( cap >= 75 )); then
    icon="󰂀"
elif (( cap >= 55 )); then
    icon="󰁾"
elif (( cap >= 35 )); then
    icon="󰁼"
elif (( cap >= 15 )); then
    icon="󰁺"
else
    icon="󰂎"
fi

printf '%s %s%%\n' "$icon" "$cap"
