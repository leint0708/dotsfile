#!/usr/bin/env python3
import html
import json
import os
import re
import subprocess
import sys

BINDINGS_FILE = os.path.expanduser("~/.config/hypr/bindings.lua")
VARS_FILE = os.path.expanduser("~/.config/hypr/variables.lua")
ROFI_THEME = os.path.expanduser("~/.config/rofi/cheatsheet.rasi")
THEMES_DIR = os.path.expanduser("~/.config/themes")


def get_theme_colors() -> tuple[str, str]:
    key_color, desc_color = "#fabd2f", "#ebdbb2"
    cur_file = os.path.join(THEMES_DIR, "current")
    if os.path.exists(cur_file):
        try:
            with open(cur_file, "r", encoding="utf-8") as f:
                name = f.read().strip()
            with open(os.path.join(THEMES_DIR, f"{name}.json"), "r", encoding="utf-8") as f:
                c = json.load(f).get("colors", {})
            key_color = c.get("accent2", key_color)
            desc_color = c.get("fg1", desc_color)
        except (OSError, json.JSONDecodeError):
            pass
    return key_color, desc_color


def get_main_mod() -> str:
    if os.path.exists(VARS_FILE):
        with open(VARS_FILE, "r", encoding="utf-8") as f:
            m = re.search(r'mainMod\s*=\s*"([^"]+)"', f.read())
            if m:
                return m.group(1)
    return "SUPER"


def infer_description(rhs: str, key: str) -> str:
    if "vars.terminal" in rhs:
        return "Open terminal (kitty)"
    if "vars.fileManager" in rhs:
        return "Open file manager (ranger)"
    if "vars.menu" in rhs:
        return "Toggle app launcher (rofi)"
    if "theme-switcher.py" in rhs:
        return "Toggle theme switcher (rofi)"
    if "wallpaper-picker.sh" in rhs:
        return "Open wallpaper changer (rofi)"
    if "wallpaper.sh" in rhs:
        return "Change wallpaper randomly"
    if "todo.toggle" in rhs or "todo.sh" in rhs:
        return "Toggle floating todo list"
    if "keybinds.py" in rhs:
        return "Toggle keybinding cheatsheet"
    if "power-menu.sh" in rhs:
        return "Toggle power menu (rofi)"
    if "wifi-menu.py" in rhs:
        return "Toggle internet / Wi-Fi menu (rofi)"
    if "screenshot.sh area" in rhs:
        return "Snipping tool — capture area (copy & save)"
    if "screenshot.sh screen" in rhs:
        return "Capture active monitor (copy & save)"
    if "screenshot.sh window" in rhs:
        return "Capture active window (copy & save)"
    if "window.close" in rhs:
        return "Close active window"
    if "hyprshutdown" in rhs:
        return "Shutdown Hyprland gracefully"
    if "hl.dsp.exit" in rhs:
        return "Exit Hyprland"
    if "window.float" in rhs:
        return "Toggle floating mode"
    if "window.center" in rhs:
        return "Center floating window"
    if "window.pin" in rhs:
        return "Pin floating window across workspaces"
    if key.endswith("+ TAB"):
        return "Switch focus between tiled & floating"
    if "window.drag" in rhs:
        return "Drag window with mouse"
    if "window.resize()" in rhs:
        return "Resize window with mouse"

    m = re.search(r'hl\.dsp\.focus\(\{\s*direction\s*=\s*"(\w+)"', rhs)
    if m:
        return f"Move focus {m.group(1)}"

    m = re.search(r'hl\.dsp\.window\.move\(\{\s*direction\s*=\s*"(\w+)"', rhs)
    if m:
        return f"Move active window {m.group(1)}"

    m = re.search(r'hl\.dsp\.window\.move\(\{\s*x\s*=\s*(-?\d+)\s*,\s*y\s*=\s*(-?\d+)', rhs)
    if m:
        x, y = int(m.group(1)), int(m.group(2))
        d = "left" if x < 0 else ("right" if x > 0 else ("up" if y < 0 else "down"))
        return f"Move floating window {d}"

    m = re.search(r'hl\.dsp\.window\.resize\(\{\s*x\s*=\s*(-?\d+)\s*,\s*y\s*=\s*(-?\d+)', rhs)
    if m:
        x, y = int(m.group(1)), int(m.group(2))
        d = "left" if x < 0 else ("right" if x > 0 else ("up" if y < 0 else "down"))
        return f"Resize active window {d}"

    if "wpctl set-volume" in rhs and "+" in rhs:
        return "Increase volume (+5%)"
    if "wpctl set-volume" in rhs and "-" in rhs:
        return "Decrease volume (-5%)"
    if "DEFAULT_AUDIO_SINK" in rhs and "set-mute" in rhs:
        return "Toggle speaker mute"
    if "DEFAULT_AUDIO_SOURCE" in rhs and "set-mute" in rhs:
        return "Toggle microphone mute"
    if "brightnessctl" in rhs and "+" in rhs:
        return "Increase brightness (+5%)"
    if "brightnessctl" in rhs and "-" in rhs:
        return "Decrease brightness (-5%)"

    return rhs.strip()


def format_key(raw: str, main_mod: str) -> str:
    key = raw.strip()
    key = re.sub(r'^mainMod\s*\.\.\s*"', main_mod, key)
    key = key.strip('"')
    key = key.replace("mouse:272", "LMB").replace("mouse:273", "RMB")
    key = key.replace("slash", "/")
    key = key.replace("XF86AudioRaiseVolume", "Vol Up")
    key = key.replace("XF86AudioLowerVolume", "Vol Down")
    key = key.replace("XF86AudioMute", "Vol Mute")
    key = key.replace("XF86AudioMicMute", "Mic Mute")
    key = key.replace("XF86MonBrightnessUp", "Brightness Up")
    key = key.replace("XF86MonBrightnessDown", "Brightness Down")
    return key


def parse_bindings() -> list[tuple[str, str]]:
    main_mod = get_main_mod()
    entries: list[tuple[str, str]] = []
    added_ws_loop = False

    if not os.path.exists(BINDINGS_FILE):
        return entries

    with open(BINDINGS_FILE, "r", encoding="utf-8") as f:
        for raw_line in f:
            line = raw_line.strip()
            if not line or line.startswith("--"):
                continue

            # Collapse the 1..10 workspace loop into two clean summary rows
            if ".. key," in line and "workspace = i" in line:
                if not added_ws_loop:
                    entries.append((f"{main_mod} + [1-9, 0]", "Switch to workspace 1-10"))
                    entries.append((f"{main_mod} + SHIFT + [1-9, 0]", "Move active window to workspace 1-10"))
                    added_ws_loop = True
                continue

            m = re.match(r'^hl\.bind\(\s*(.+?)\s*,\s*(.+?)\s*\)(?:\s*--\s*(.*))?$', line)
            if not m:
                # Handle multiline function binds like `hl.bind(mainMod .. " + TAB", function()`
                m = re.match(r'^hl\.bind\(\s*(.+?)\s*,\s*(function\(\).*)$', line)
            if not m:
                continue

            raw_key, rhs = m.group(1), m.group(2)
            comment = m.group(3).strip() if m.lastindex and m.lastindex >= 3 and m.group(3) else ""

            key = format_key(raw_key, main_mod)
            desc = re.sub(r'^desc:\s*', '', comment) if comment else infer_description(rhs, key)
            entries.append((key, desc))

    return entries


def build_rows(entries: list[tuple[str, str]]) -> str:
    if not entries:
        return ""
    key_color, desc_color = get_theme_colors()
    col_width = max(len(k) for k, _ in entries) + 3
    rows = []
    for key, desc in entries:
        padded_key = html.escape(key.ljust(col_width))
        esc_desc = html.escape(desc)
        rows.append(
            f"<span foreground='{key_color}' weight='bold'>{padded_key}</span>"
            f"<span foreground='{desc_color}'>{esc_desc}</span>"
        )
    return "\n".join(rows)


def main() -> None:
    if "--print" in sys.argv:
        for k, d in parse_bindings():
            print(f"{k:<28} {d}")
        return

    # Toggle: close rofi if already running
    if subprocess.run(["pkill", "-x", "rofi"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0:
        return

    rows = build_rows(parse_bindings())
    subprocess.run(
        [
            "rofi",
            "-dmenu",
            "-i",
            "-markup-rows",
            "-no-custom",
            "-p", " ",
            "-theme", ROFI_THEME,
        ],
        input=rows,
        text=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


if __name__ == "__main__":
    main()
