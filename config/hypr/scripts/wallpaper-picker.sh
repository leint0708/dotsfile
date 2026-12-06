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
CACHE_DIR="${XDG_CACHE_HOME:-${HOME}/.cache}/rofi-wallpaper-thumbs/${CURRENT_THEME:-default}"
STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/hypr-wallpaper-current"
ROFI_THEME="${HOME}/.config/rofi/wallpaper.rasi"

DRY_RUN=0
if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=1
fi

# Toggle: close rofi if already running
if (( DRY_RUN == 0 )) && pkill -x rofi >/dev/null 2>&1; then
    exit 0
fi

if [[ ! -d "$WALLPAPER_DIR" ]]; then
    echo "Wallpaper directory not found: $WALLPAPER_DIR" >&2
    exit 1
fi

mapfile -d '' -t wallpapers < <(
    find "$WALLPAPER_DIR" -maxdepth 1 -type f \
        \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' -o -iname '*.bmp' -o -iname '*.avif' -o -iname '*.jxl' \) \
        -print0 | LC_ALL=C sort -z -V
)

if (( ${#wallpapers[@]} == 0 )); then
    echo "No wallpapers found in $WALLPAPER_DIR" >&2
    exit 1
fi

mkdir -p "$CACHE_DIR"

current=""
if [[ -f "$STATE_FILE" ]]; then
    current="$(<"$STATE_FILE")"
fi

selected_row=0
names=()
thumbs=()

for i in "${!wallpapers[@]}"; do
    img="${wallpapers[$i]}"
    name="$(basename "$img")"
    thumb="${CACHE_DIR}/${name}.png"

    if [[ ! -f "$thumb" || "$img" -nt "$thumb" ]]; then
        if command -v magick >/dev/null 2>&1; then
            if ! magick "${img}[0]" -filter Lanczos -resize 280x175 -unsharp 0x0.5+0.5+0.02 -background none -gravity center -extent 280x175 -strip "$thumb" 2>/dev/null; then
                thumb="$img"
            fi
        else
            thumb="$img"
        fi
    fi

    if [[ "$img" == "$current" ]]; then
        selected_row="$i"
    fi

    names+=("$name")
    thumbs+=("$thumb")
done

if (( DRY_RUN == 1 )); then
    for i in "${!names[@]}"; do
        printf '%2d: %-24s -> %s\n' "$i" "${names[$i]}" "${thumbs[$i]}"
    done
    printf 'selected_row=%d\n' "$selected_row"
    exit 0
fi

chosen_name="$(
    for i in "${!names[@]}"; do
        printf '%s\0icon\x1f%s\n' "${names[$i]}" "${thumbs[$i]}"
    done | rofi \
        -dmenu \
        -show-icons \
        -no-custom \
        -selected-row "$selected_row" \
        -kb-move-char-back "" \
        -kb-move-char-forward "" \
        -kb-row-left "Left,h" \
        -kb-row-right "Right,l" \
        -kb-row-up "Up,k" \
        -kb-row-down "Down,j" \
        -kb-cancel "Escape,q,Control+g,Control+bracketleft,MouseSecondary" \
        -theme "$ROFI_THEME"
)" || exit 0

[[ -z "$chosen_name" ]] && exit 0

chosen="${WALLPAPER_DIR}/${chosen_name}"
[[ ! -f "$chosen" ]] && exit 1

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

if ! "$WW" query >/dev/null 2>&1; then
    setsid -f "$WW_DAEMON" >/dev/null 2>&1 </dev/null
    for _ in $(seq 1 50); do
        if "$WW" query >/dev/null 2>&1; then
            break
        fi
        sleep 0.1
    done
fi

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
