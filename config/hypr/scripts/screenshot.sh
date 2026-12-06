#!/usr/bin/env bash
# Hyprland snipping / screenshot tool powered by grim + slurp + wl-copy
# Usage: screenshot.sh [area|screen|window]
set -euo pipefail

MODE="${1:-area}"
SAVE_DIR="${HOME}/Pictures/Screenshots"
mkdir -p "$SAVE_DIR"
OUT_FILE="${SAVE_DIR}/screenshot-$(date +%Y%m%d-%H%M%S).png"

notify() {
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -a "Screenshot" "$@" >/dev/null 2>&1 || true
    fi
}

if ! command -v grim >/dev/null 2>&1; then
    notify -u critical "Screenshot" "grim is not installed (sudo pacman -S grim slurp)"
    exit 1
fi

# Pull border & dim overlay colors from active Hyprland theme
load_slurp_colors() {
    python3 -c '
import json, os
home = os.path.expanduser("~")
tdir = os.path.join(home, ".config", "themes")
name = "gruvbox"
cf = os.path.join(tdir, "current")
if os.path.exists(cf):
    name = open(cf).read().strip() or name
bg, accent = "#1d2021", "#fe8019"
jf = os.path.join(tdir, f"{name}.json")
if os.path.exists(jf):
    c = json.load(open(jf)).get("colors", {})
    bg = c.get("bg0_h", bg)
    accent = c.get("accent", accent)
print(bg.lstrip("#") + "88", accent.lstrip("#") + "ff")
' 2>/dev/null || echo "1d202188 fe8019ff"
}

case "$MODE" in
    area)
        if ! command -v slurp >/dev/null 2>&1; then
            notify -u critical "Screenshot" "slurp is not installed (sudo pacman -S slurp)"
            exit 1
        fi
        # Toggle/avoid stacking multiple slurp instances
        if pgrep -x slurp >/dev/null 2>&1; then
            pkill -x slurp
            exit 0
        fi
        read -r dim_bg border_col <<< "$(load_slurp_colors)"
        region="$(slurp -b "$dim_bg" -c "$border_col" -s "00000000" -w 2)" || exit 0
        [[ -z "$region" ]] && exit 0
        grim -g "$region" "$OUT_FILE"
        ;;

    screen)
        monitor="$(hyprctl monitors -j | python3 -c 'import json,sys; ms=json.load(sys.stdin); print(next((m["name"] for m in ms if m.get("focused")), ms[0]["name"] if ms else ""))')"
        if [[ -n "$monitor" ]]; then
            grim -o "$monitor" "$OUT_FILE"
        else
            grim "$OUT_FILE"
        fi
        ;;

    window)
        geom="$(hyprctl activewindow -j | python3 -c 'import json,sys; w=json.load(sys.stdin); at=w.get("at",[0,0]); sz=w.get("size",[0,0]); print(f"{at[0]},{at[1]} {sz[0]}x{sz[1]}" if sz[0]>0 and sz[1]>0 else "")')"
        [[ -z "$geom" ]] && exit 1
        grim -g "$geom" "$OUT_FILE"
        ;;

    *)
        echo "Usage: $0 [area|screen|window]" >&2
        exit 1
        ;;
esac

if command -v wl-copy >/dev/null 2>&1; then
    wl-copy --type image/png < "$OUT_FILE"
fi

notify -i "$OUT_FILE" "Screenshot Saved" "Copied to clipboard · $(basename "$OUT_FILE")"
