# Hyprland Dotfiles

Arch / CachyOS + Hyprland (`0.57+` Lua config) minimalist rice featuring sharp square borders, `GeistMono Nerd Font`, and a live Rofi theme switcher (**Gruvbox Dark** & **Tokyo Night**).

## Stack

- **WM / Compositor**: Hyprland (modular Lua config) + UWSM + Hyprlock + Qt6 SDDM theme
- **Bar**: Waybar (minimalist top bar, Japanese kanji workspaces, MPRIS, todo counter, Wi-Fi menu, battery, live-themed calendar)
- **Menus**: Rofi (app launcher, keybinding cheatsheet, Wi-Fi/Ethernet menu, uncropped wallpaper picker, 5-action power menu, live theme switcher)
- **Wallpaper & Screenshots**: `awww` (per-theme wallpaper folders + random transitions), `grim` + `slurp` (`SUPER + SHIFT + S` / `Print`)
- **Terminal & Shell**: Kitty + Zsh + Powerlevel10k + Neofetch (live theme image sync) + Cava (live gradient sync)
- **Apps**: Neovim (`lazy.nvim`, live theme & `lualine` sync), Ranger (`bat` previews + `ranger_devicons`), `imv`, Firefox (live AutoConfig theme sync), Spotify / Spicetify (`SystemSync` live color sync)
- **Desktop Extras**: Floating zero-UI Neovim todo window (`~/todo-list.md` with `blink.cmp` + `nvim-autopairs` + `mini.surround`), Fcitx5 + Bamboo IME, GTK3/GTK4 + KDE/Qt6 + fontconfig

## Keybindings

| Keybind | Action |
|---|---|
| `SUPER + RETURN` | Terminal (`kitty`) |
| `SUPER + E` | File manager (`ranger`) |
| `SUPER + SPACE` | App launcher (`rofi`) |
| `SUPER + T` | Wallpaper changer (`rofi`) |
| `SUPER + SHIFT + T` | Theme switcher (`rofi`) |
| `SUPER + I` | Wi-Fi / Ethernet menu (`rofi`) |
| `SUPER + N` | Toggle floating todo list |
| `SUPER + SHIFT + S` / `Print` | Screenshot (area / screen / window) |
| `SUPER + /` | Keybinding cheatsheet (`rofi`) |
| `SUPER + W` | Close active window |
| `SUPER + SHIFT + Q` | Power menu (`rofi`) |
| `SUPER + H/J/K/L` | Focus window |
| `SUPER + SHIFT + H/J/K/L` | Move window |
| `SUPER + 1-9, 0` | Switch workspace 1–10 |

## Structure

```text
dotsfile/
├── config/          # Copied into ~/.config/
│   ├── hypr/        # Hyprland Lua configs, hyprlock & scripts
│   ├── waybar/      # Waybar layout, styles, and custom scripts
│   ├── rofi/        # Rofi configs & themes (launcher, wifi, cheatsheet, wallpaper, power, theme)
│   ├── kitty/       # Kitty terminal config & synced color.conf
│   ├── nvim/        # Neovim lazy.nvim setup (live theme + lualine sync)
│   ├── cava/        # Cava audio visualizer config & live-synced theme
│   ├── spicetify/   # Spicetify config & live-synced SystemSync theme
│   ├── themes/      # JSON palettes (gruvbox.json, tokyonight.json) & Firefox AutoConfig sync
│   ├── ranger/      # Ranger file manager config & bat scope
│   ├── imv/         # Image viewer config
│   ├── neofetch/    # Neofetch config
│   ├── uwsm/        # UWSM Hyprland environment
│   ├── gtk-3.0/     # GTK3 dark settings & live theme overrides
│   ├── gtk-4.0/     # GTK4 dark settings & live theme overrides
│   ├── fontconfig/  # RGB subpixel font rendering
│   └── fcitx5/      # Fcitx5 + Bamboo IME config
├── home/            # Copied into ~/ (.zshrc, .p10k.zsh)
├── local/           # Copied into ~/.local/ (neofetch, wallpapers, assets, SDDM theme)
└── packages.txt     # Package list
```

## Theme Switching

Switch theme anytime via **`SUPER + SHIFT + T`** or:

```bash
~/.config/hypr/scripts/theme-switcher.py --apply tokyonight
```
