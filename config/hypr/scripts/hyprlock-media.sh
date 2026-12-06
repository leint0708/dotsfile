#!/usr/bin/env bash
# Apple Music-style media player data & album art helper for Hyprlock
set -euo pipefail

MODE="${1:-title}"
CACHE_DIR="${XDG_CACHE_HOME:-${HOME}/.cache}/hyprlock-media"
ART_OUT="${HOME}/.cache/hyprlock-art.png"
ART_URL_CACHE="${CACHE_DIR}/last-url"
ART_EMPTY="${CACHE_DIR}/empty.png"
mkdir -p "$CACHE_DIR"

pango_escape() {
    local s="$1"
    s="${s//&/&amp;}"
    s="${s//</&lt;}"
    s="${s//>/&gt;}"
    printf '%s' "$s"
}

truncate_str() {
    local s="$1"
    local max="$2"
    if (( ${#s} > max )); then
        printf '%s…' "${s:0:$((max - 1))}"
    else
        printf '%s' "$s"
    fi
}

load_theme_colors() {
    python3 -c '
import json, os
home = os.path.expanduser("~")
tdir = os.path.join(home, ".config", "themes")
name = "gruvbox"
cf = os.path.join(tdir, "current")
if os.path.exists(cf):
    name = open(cf).read().strip() or name
c = {"bg0_h":"#1d2021","bg1":"#3c3836","bg2":"#504945","fg0":"#fbf1c7","gray":"#928374","accent":"#fe8019"}
jf = os.path.join(tdir, f"{name}.json")
if os.path.exists(jf):
    c.update(json.load(open(jf)).get("colors", {}))
print(c["bg0_h"], c["bg1"], c["bg2"], c["fg0"], c["gray"], c["accent"])
' 2>/dev/null || echo "#1d2021 #3c3836 #504945 #fbf1c7 #928374 #fe8019"
}

ensure_empty_art() {
    read -r bg0_h bg1 bg2 fg0 gray accent <<< "$(load_theme_colors)"
    local sig="${bg1}_${gray}"
    local sig_file="${CACHE_DIR}/empty.sig"
    if [[ ! -f "$ART_EMPTY" || "$(cat "$sig_file" 2>/dev/null || true)" != "$sig" ]]; then
        if command -v magick >/dev/null 2>&1; then
            magick -size 256x256 "xc:${bg1}" \
                -gravity center -fill "$gray" -font "GeistMono-Nerd-Font-Regular" -pointsize 96 \
                -annotate +0+0 "" "$ART_EMPTY" 2>/dev/null || \
            magick -size 256x256 "xc:${bg1}" "$ART_EMPTY" 2>/dev/null || true
            printf '%s' "$sig" > "$sig_file"
        fi
    fi
}

status="$(playerctl status 2>/dev/null || true)"

case "$MODE" in
    title)
        if [[ -z "$status" || "$status" == "Stopped" ]]; then
            printf 'Not Playing\n'
            exit 0
        fi
        title="$(playerctl metadata --format '{{title}}' 2>/dev/null || true)"
        [[ -z "$title" ]] && title="Not Playing"
        printf '%s\n' "$(pango_escape "$(truncate_str "$title" 28)")"
        ;;

    artist)
        if [[ -z "$status" || "$status" == "Stopped" ]]; then
            printf 'No active media\n'
            exit 0
        fi
        artist="$(playerctl metadata --format '{{artist}}' 2>/dev/null || true)"
        player="$(playerctl metadata --format '{{playerName}}' 2>/dev/null || true)"
        case "$player" in
            spotify*) picon=""; pname="Spotify" ;;
            firefox*) picon=""; pname="Firefox" ;;
            chromium*|chrome*|brave*) picon=""; pname="Browser" ;;
            vlc*)     picon=""; pname="VLC" ;;
            *)        picon=""; pname="${player:-Media}" ;;
        esac
        if [[ -n "$artist" ]]; then
            out="${picon}  ${artist}"
        else
            out="${picon}  ${pname}"
        fi
        printf '%s\n' "$(pango_escape "$(truncate_str "$out" 30)")"
        ;;

    toggle)
        if [[ "$status" == "Playing" ]]; then
            printf '  \n'
        else
            printf '  \n'
        fi
        ;;

    progress)
        read -r bg0_h bg1 bg2 fg0 gray accent <<< "$(load_theme_colors)"
        bar_len=22
        if [[ -z "$status" || "$status" == "Stopped" ]]; then
            track="$(printf '─%.0s' $(seq 1 $bar_len))"
            printf '<span foreground="%s">0:00</span>  <span foreground="%s">%s</span>  <span foreground="%s">0:00</span>\n' \
                "$gray" "$bg2" "$track" "$gray"
            exit 0
        fi

        pos_s="$(playerctl position 2>/dev/null | awk '{printf "%d", $1}' || echo 0)"
        len_us="$(playerctl metadata mpris:length 2>/dev/null || true)"
        len_s=0
        if [[ "$len_us" =~ ^[0-9]+$ ]] && (( len_us > 0 )); then
            len_s=$(( len_us / 1000000 ))
        fi

        fmt_time() {
            local t="$1"
            printf '%d:%02d' $(( t / 60 )) $(( t % 60 ))
        }

        if (( len_s > 0 )); then
            (( pos_s > len_s )) && pos_s=$len_s
            filled=$(( pos_s * bar_len / len_s ))
            (( filled > bar_len )) && filled=$bar_len
            rem=$(( bar_len - filled ))
            left_bar=""
            right_bar=""
            (( filled > 0 )) && left_bar="$(printf '━%.0s' $(seq 1 $filled))"
            (( rem > 0 )) && right_bar="$(printf '─%.0s' $(seq 1 $rem))"
            printf '<span foreground="%s">%s</span> <span foreground="%s">%s</span><span foreground="%s">●</span><span foreground="%s">%s</span> <span foreground="%s">%s</span>\n' \
                "$gray" "$(fmt_time "$pos_s")" \
                "$accent" "$left_bar" "$fg0" "$bg2" "$right_bar" \
                "$gray" "$(fmt_time "$len_s")"
        else
            # Live stream or player without duration metadata
            half=$(( bar_len / 2 ))
            left_bar="$(printf '━%.0s' $(seq 1 $half))"
            right_bar="$(printf '─%.0s' $(seq 1 $((bar_len - half))))"
            if [[ "$status" == "Playing" ]]; then
                printf '<span foreground="%s">%s</span> <span foreground="%s">%s</span><span foreground="%s">●</span><span foreground="%s">%s</span> <span foreground="%s">LIVE</span>\n' \
                    "$gray" "$(fmt_time "$pos_s")" \
                    "$accent" "$left_bar" "$fg0" "$bg2" "$right_bar" \
                    "$accent"
            else
                printf '<span foreground="%s">%s</span> <span foreground="%s">%s</span><span foreground="%s">●</span><span foreground="%s">%s</span> <span foreground="%s">PAUSED</span>\n' \
                    "$gray" "$(fmt_time "$pos_s")" \
                    "$gray" "$left_bar" "$fg0" "$bg2" "$right_bar" \
                    "$gray"
            fi
        fi
        ;;

    art)
        ensure_empty_art
        art_url=""
        if [[ -n "$status" && "$status" != "Stopped" ]]; then
            art_url="$(playerctl metadata mpris:artUrl 2>/dev/null || true)"
        fi

        if [[ -z "$art_url" ]]; then
            cp -f "$ART_EMPTY" "$ART_OUT" 2>/dev/null || true
            printf '%s\n' "$ART_OUT"
            exit 0
        fi

        last_url="$(cat "$ART_URL_CACHE" 2>/dev/null || true)"
        if [[ "$art_url" == "$last_url" && -f "$ART_OUT" ]]; then
            printf '%s\n' "$ART_OUT"
            exit 0
        fi

        src_file=""
        if [[ "$art_url" == file://* ]]; then
            # Decode URL-encoded local file path
            src_file="$(python3 -c 'import sys, urllib.parse; print(urllib.parse.unquote(sys.argv[1][7:]))' "$art_url")"
        elif [[ "$art_url" == http://* || "$art_url" == https://* ]]; then
            tmp_dl="${CACHE_DIR}/dl.img"
            if curl -fsSL --max-time 3 "$art_url" -o "$tmp_dl" 2>/dev/null; then
                src_file="$tmp_dl"
            fi
        fi

        if [[ -n "$src_file" && -f "$src_file" ]] && command -v magick >/dev/null 2>&1; then
            if magick "${src_file}[0]" -auto-orient -gravity center -crop 1:1 +repage -filter Lanczos -resize 256x256 "$ART_OUT" 2>/dev/null; then
                printf '%s' "$art_url" > "$ART_URL_CACHE"
                printf '%s\n' "$ART_OUT"
                exit 0
            fi
        fi

        cp -f "$ART_EMPTY" "$ART_OUT" 2>/dev/null || true
        printf '%s\n' "$ART_OUT"
        ;;
esac
