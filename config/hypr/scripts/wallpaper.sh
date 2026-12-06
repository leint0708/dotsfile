#!/usr/bin/env bash
set -euo pipefail

WALLPAPER_ROOT="${HOME}/.local/share/assets/wallpaper"
THEME_FILE="${HOME}/.config/themes/current"
CURRENT_THEME="gruvbox"
if [[ -f "$THEME_FILE" ]]; then
    CURRENT_THEME="$(tr -d '[:space:]' < "$THEME_FILE")"
fi
if [[ -n "$CURRENT_THEME" && -d "${WALLPAPER_ROOT}/${CURRENT_THEME}" ]]; then
    WALLPAPER_DIR="${WALLPAPER_ROOT}/${CURRENT_THEME}"
else
    WALLPAPER_DIR="${WALLPAPER_ROOT}"
fi
STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/hypr-wallpaper-current"

if command -v awww >/dev/null 2>&1; then
    WW="awww"
    WW_DAEMON="awww-daemon"
elif command -v swww >/dev/null 2>&1; then
    WW="swww"
    WW_DAEMON="swww-daemon"
else
    echo "Neither awww nor swww is installed." >&2
    exit 1
fi

# Start daemon if not running and wait until it accepts queries
if ! "$WW" query >/dev/null 2>&1; then
    setsid -f "$WW_DAEMON" >/dev/null 2>&1 </dev/null
    for _ in $(seq 1 50); do
        if "$WW" query >/dev/null 2>&1; then
            break
        fi
        sleep 0.1
    done
fi

mapfile -d '' -t wallpapers < <(
    find "$WALLPAPER_DIR" -maxdepth 1 -type f \
        \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' -o -iname '*.bmp' -o -iname '*.avif' -o -iname '*.jxl' \) \
        -print0
)

if (( ${#wallpapers[@]} == 0 )); then
    echo "No wallpapers found in $WALLPAPER_DIR" >&2
    exit 1
fi

current=""
if [[ -f "$STATE_FILE" ]]; then
    current="$(<"$STATE_FILE")"
fi

candidates=()
for w in "${wallpapers[@]}"; do
    if (( ${#wallpapers[@]} > 1 )) && [[ "$w" == "$current" ]]; then
        continue
    fi
    candidates+=("$w")
done

chosen="${candidates[RANDOM % ${#candidates[@]}]}"
printf '%s' "$chosen" > "$STATE_FILE"
ln -sf "$chosen" "${HOME}/.cache/hyprlock-wallpaper.png"
for sddm_bg in "${HOME}/.local/share/sddm-theme/hyprlock-style/background.png" "/usr/share/sddm/themes/hyprlock-style/background.png"; do
    if [[ -w "$sddm_bg" ]]; then
        cat "$chosen" > "$sddm_bg" 2>/dev/null || true
    fi
done

exec "$WW" img "$chosen" \
    --transition-type random \
    --transition-fps 60 \
    --transition-duration 1
