#!/usr/bin/env python3
"""Rofi Wi-Fi & Network manager menu backed by nmcli (synced with active theme)."""

import html
import json
import os
import subprocess
import sys

ROFI_THEME = os.path.expanduser("~/.config/rofi/wifi.rasi")
THEMES_DIR = os.path.expanduser("~/.config/themes")


def get_theme_colors() -> dict[str, str]:
    defaults = {
        "accent": "#fe8019",
        "accent2": "#fabd2f",
        "green": "#b8bb26",
        "red": "#fb4934",
        "blue": "#83a598",
        "fg0": "#fbf1c7",
        "fg1": "#ebdbb2",
        "gray": "#928374",
    }
    cur_file = os.path.join(THEMES_DIR, "current")
    if os.path.exists(cur_file):
        try:
            with open(cur_file, "r", encoding="utf-8") as f:
                name = f.read().strip()
            with open(os.path.join(THEMES_DIR, f"{name}.json"), "r", encoding="utf-8") as f:
                c = json.load(f).get("colors", {})
            defaults.update({k: c[k] for k in defaults if k in c})
        except (OSError, json.JSONDecodeError):
            pass
    return defaults


def run_nmcli(*args: str, timeout: int = 20) -> subprocess.CompletedProcess:
    return subprocess.run(
        ["nmcli", *args],
        text=True,
        capture_output=True,
        timeout=timeout,
    )


def split_nmcli_escaped(line: str) -> list[str]:
    """Split an nmcli -t line on unescaped ':' characters."""
    fields: list[str] = []
    buf: list[str] = []
    escaped = False
    for ch in line:
        if escaped:
            buf.append(ch)
            escaped = False
        elif ch == "\\":
            escaped = True
        elif ch == ":":
            fields.append("".join(buf))
            buf = []
        else:
            buf.append(ch)
    fields.append("".join(buf))
    return fields


def notify(title: str, body: str, urgency: str = "normal") -> None:
    try:
        subprocess.Popen(
            ["notify-send", "-u", urgency, "-a", "Network", title, body],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    except OSError:
        pass


def wifi_enabled() -> bool:
    proc = run_nmcli("radio", "wifi")
    return proc.stdout.strip().lower() == "enabled"


def get_devices() -> list[dict]:
    proc = run_nmcli("-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "device", "status")
    devices = []
    for line in proc.stdout.splitlines():
        if not line.strip():
            continue
        parts = split_nmcli_escaped(line)
        if len(parts) >= 4:
            devices.append(
                {
                    "device": parts[0],
                    "type": parts[1],
                    "state": parts[2],
                    "connection": parts[3],
                }
            )
    return devices


def get_saved_ethernet_name() -> str:
    """Return the first saved 802-3-ethernet connection name, if any."""
    proc = run_nmcli("-t", "-f", "NAME,TYPE", "connection", "show")
    for line in proc.stdout.splitlines():
        if not line.strip():
            continue
        parts = split_nmcli_escaped(line)
        if len(parts) >= 2 and parts[1] == "802-3-ethernet":
            return parts[0]
    return ""


def get_saved_wifi_profiles() -> dict[str, str]:
    """Return mapping of SSID -> connection name for saved 802-11-wireless profiles."""
    proc = run_nmcli("-t", "-f", "NAME,TYPE", "connection", "show")
    saved: dict[str, str] = {}
    for line in proc.stdout.splitlines():
        if not line.strip():
            continue
        parts = split_nmcli_escaped(line)
        if len(parts) >= 2 and parts[1] == "802-11-wireless":
            conn_name = parts[0]
            ssid_proc = run_nmcli("-g", "802-11-wireless.ssid", "connection", "show", conn_name)
            ssid = ssid_proc.stdout.strip() or conn_name
            saved[ssid] = conn_name
    return saved


def get_wifi_networks(rescan: bool = False) -> list[dict]:
    args = ["-t", "-f", "IN-USE,SIGNAL,SECURITY,SSID", "device", "wifi", "list"]
    if rescan:
        args.extend(["--rescan", "yes"])
    else:
        args.extend(["--rescan", "no"])
    proc = run_nmcli(*args, timeout=25)
    by_ssid: dict[str, dict] = {}
    for line in proc.stdout.splitlines():
        if not line.strip():
            continue
        parts = split_nmcli_escaped(line)
        if len(parts) < 4:
            continue
        in_use = parts[0].strip() == "*"
        try:
            signal = int(parts[1].strip())
        except ValueError:
            signal = 0
        security = parts[2].strip()
        ssid = parts[3].strip()
        if not ssid:
            continue
        existing = by_ssid.get(ssid)
        if existing is None or in_use or (not existing["in_use"] and signal > existing["signal"]):
            by_ssid[ssid] = {
                "ssid": ssid,
                "signal": signal,
                "security": security,
                "in_use": in_use,
            }
    networks = list(by_ssid.values())
    networks.sort(key=lambda n: (not n["in_use"], -n["signal"], n["ssid"].lower()))
    return networks


def signal_icon(strength: int) -> str:
    if strength >= 75:
        return "󰤨"
    if strength >= 50:
        return "󰤥"
    if strength >= 25:
        return "󰤢"
    return "󰤟"


def rofi_menu(prompt: str, rows: list[str], placeholder: str = "Search Wi-Fi ...") -> int | None:
    proc = subprocess.run(
        [
            "rofi",
            "-dmenu",
            "-i",
            "-markup-rows",
            "-no-custom",
            "-format", "i",
            "-p", prompt,
            "-theme", ROFI_THEME,
            "-theme-str", f'entry {{ placeholder: "{placeholder}"; }}',
        ],
        input="\n".join(rows),
        text=True,
        capture_output=True,
    )
    if proc.returncode != 0:
        return None
    out = proc.stdout.strip()
    return int(out) if out.isdigit() else None


def rofi_input(prompt: str, placeholder: str, password: bool = False) -> str | None:
    cmd = [
        "rofi",
        "-dmenu",
        "-lines", "0",
        "-p", prompt,
        "-theme", ROFI_THEME,
        "-theme-str", f'listview {{ enabled: false; }} entry {{ placeholder: "{placeholder}"; }}',
    ]
    if password:
        cmd.append("-password")
    proc = subprocess.run(cmd, input="", text=True, capture_output=True)
    if proc.returncode != 0:
        return None
    return proc.stdout.rstrip("\n")


def connect_wifi(ssid: str, security: str, saved_profiles: dict[str, str], hidden: bool = False) -> None:
    if not hidden and ssid in saved_profiles:
        conn_name = saved_profiles[ssid]
        res = run_nmcli("connection", "up", conn_name, timeout=30)
        if res.returncode == 0:
            notify("Wi-Fi Connected", f"Connected to {ssid}")
            return
        # Saved profile failed (e.g., password changed) -> fall through to password prompt

    is_secured = bool(security and security != "--") or hidden
    if is_secured:
        pw = rofi_input(f"  {ssid}", "Enter password ...", password=True)
        if pw is None:
            return
        cmd = ["device", "wifi", "connect", ssid]
        if pw:
            cmd.extend(["password", pw])
        if hidden:
            cmd.extend(["hidden", "yes"])
        res = run_nmcli(*cmd, timeout=30)
    else:
        res = run_nmcli("device", "wifi", "connect", ssid, timeout=30)

    if res.returncode == 0:
        notify("Wi-Fi Connected", f"Connected to {ssid}")
    else:
        err = (res.stderr or res.stdout).strip() or "Failed to connect"
        notify("Wi-Fi Connection Failed", f"{ssid}: {err}", urgency="critical")


def handle_active_wifi(net: dict, saved_profiles: dict[str, str], colors: dict[str, str]) -> bool:
    """Show actions for currently connected Wi-Fi. Returns True to return to main menu."""
    ssid = net["ssid"]
    conn_name = saved_profiles.get(ssid, ssid)
    rows = [
        f"<span foreground='{colors['red']}'>󰖪</span>   Disconnect {html.escape(ssid)}",
        f"<span foreground='{colors['accent']}'></span>   Forget {html.escape(ssid)}",
        f"<span foreground='{colors['gray']}'></span>   Back",
    ]
    choice = rofi_menu(f"󰤨  {ssid}", rows, placeholder="Choose action ...")
    if choice is None:
        return False
    if choice == 0:
        res = run_nmcli("connection", "down", conn_name)
        if res.returncode == 0:
            notify("Wi-Fi Disconnected", f"Disconnected from {ssid}")
        else:
            notify("Disconnect Failed", (res.stderr or res.stdout).strip(), urgency="critical")
        return False
    if choice == 1:
        res = run_nmcli("connection", "delete", conn_name)
        if res.returncode == 0:
            notify("Wi-Fi Forgotten", f"Removed saved profile for {ssid}")
        else:
            notify("Forget Failed", (res.stderr or res.stdout).strip(), urgency="critical")
        return False
    return True


def build_menu_entries(rescan: bool = False) -> tuple[list[str], list[dict]]:
    colors = get_theme_colors()
    devices = get_devices()
    enabled = wifi_enabled()
    saved = get_saved_wifi_profiles() if enabled else {}

    rows: list[str] = []
    actions: list[dict] = []

    # Wired Ethernet connections (shown whether connected, disconnected, or unplugged)
    saved_eth = get_saved_ethernet_name()
    for dev in devices:
        if dev["type"] != "ethernet":
            continue
        state = dev["state"]
        if state == "connected":
            cname = dev["connection"] or saved_eth or dev["device"]
            rows.append(
                f"<span foreground='{colors['green']}'>󰈀</span>   "
                f"<span foreground='{colors['fg0']}'><b>{html.escape(cname)}</b></span>  "
                f"<span foreground='{colors['green']}'>✓ Ethernet</span>"
            )
            actions.append({"kind": "eth-down", "device": dev["device"], "name": cname})
        elif state == "unavailable":
            label = saved_eth or f"Ethernet ({dev['device']})"
            rows.append(
                f"<span foreground='{colors['gray']}'>󰈂</span>   "
                f"<span foreground='{colors['gray']}'>{html.escape(label)}</span>  "
                f"<span foreground='{colors['gray']}'>No cable</span>"
            )
            actions.append({"kind": "eth-unavailable", "device": dev["device"], "name": label})
        else:
            cname = saved_eth or f"Ethernet ({dev['device']})"
            rows.append(
                f"<span foreground='{colors['accent2']}'>󰈀</span>   "
                f"<span foreground='{colors['fg1']}'>{html.escape(cname)}</span>  "
                f"<span foreground='{colors['gray']}'>Disconnected</span>"
            )
            actions.append({"kind": "eth-up", "device": dev["device"], "name": cname, "conn": saved_eth})

    # Wi-Fi networks first when enabled
    if enabled:
        networks = get_wifi_networks(rescan=rescan)
        for net in networks:
            ssid = net["ssid"]
            sig = net["signal"]
            sec = net["security"]
            icon = signal_icon(sig)
            lock = "" if (sec and sec != "--") else ""
            icon_color = colors["green"] if net["in_use"] else colors["accent2"]
            name_color = colors["fg0"] if net["in_use"] else colors["fg1"]

            badges = []
            if net["in_use"]:
                badges.append(f"<span foreground='{colors['green']}'>✓ Connected</span>")
            elif ssid in saved:
                badges.append(f"<span foreground='{colors['blue']}'>Saved</span>")
            badges.append(f"<span foreground='{colors['gray']}'>{sig}% {lock}</span>")

            row = (
                f"<span foreground='{icon_color}'>{icon}</span>   "
                f"<span foreground='{name_color}'>{html.escape(ssid)}</span>   "
                + "  ".join(badges)
            )
            rows.append(row)
            actions.append({"kind": "wifi", "net": net, "saved": saved})

        rows.append(f"<span foreground='{colors['accent2']}'>󰑐</span>   Rescan Wi-Fi")
        actions.append({"kind": "rescan"})

        rows.append(f"<span foreground='{colors['blue']}'>󰌿</span>   Connect to Hidden Network")
        actions.append({"kind": "hidden"})

        rows.append(f"<span foreground='{colors['red']}'>󰖪</span>   Disable Wi-Fi")
        actions.append({"kind": "toggle-wifi", "enable": False})
    else:
        rows.append(f"<span foreground='{colors['green']}'>󰖩</span>   Enable Wi-Fi")
        actions.append({"kind": "toggle-wifi", "enable": True})

    return rows, actions


def main() -> None:
    if "--print" in sys.argv:
        rows, _ = build_menu_entries(rescan=False)
        print("\n".join(rows))
        return

    # Toggle: close rofi if already running
    if subprocess.run(["pkill", "-x", "rofi"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0:
        return

    rescan = False
    while True:
        colors = get_theme_colors()
        rows, actions = build_menu_entries(rescan=rescan)
        rescan = False

        idx = rofi_menu(" ", rows)
        if idx is None or not (0 <= idx < len(actions)):
            return

        action = actions[idx]
        kind = action["kind"]

        if kind == "rescan":
            rescan = True
            continue
        if kind == "toggle-wifi":
            state = "on" if action["enable"] else "off"
            run_nmcli("radio", "wifi", state)
            notify("Wi-Fi", f"Wi-Fi turned {state}")
            if action["enable"]:
                rescan = True
                continue
            return
        if kind == "eth-down":
            res = run_nmcli("device", "disconnect", action["device"])
            if res.returncode == 0:
                notify("Ethernet Disconnected", f"Disconnected {action['name']}")
            else:
                notify("Ethernet Error", (res.stderr or res.stdout).strip(), urgency="critical")
            return
        if kind == "eth-up":
            res = run_nmcli("device", "connect", action["device"], timeout=25)
            if res.returncode != 0 and action.get("conn"):
                res = run_nmcli("connection", "up", action["conn"], timeout=25)
            if res.returncode == 0:
                notify("Ethernet Connected", f"Connected {action['name']}")
            else:
                notify("Ethernet Failed", (res.stderr or res.stdout).strip(), urgency="critical")
            return
        if kind == "eth-unavailable":
            notify("Ethernet Unavailable", f"No cable detected on {action['device']}")
            return
        if kind == "hidden":
            ssid = rofi_input("󰌿  Hidden SSID", "Enter network name ...")
            if not ssid:
                return
            connect_wifi(ssid, "WPA2", {}, hidden=True)
            return
        if kind == "wifi":
            net = action["net"]
            saved = action["saved"]
            if net["in_use"]:
                if handle_active_wifi(net, saved, colors):
                    continue
                return
            connect_wifi(net["ssid"], net["security"], saved)
            return


if __name__ == "__main__":
    main()
