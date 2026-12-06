# Hyprland Dotfiles

Arch Linux + Hyprland (`0.57+` Lua config) minimalist rice featuring sharp square borders, `GeistMono Nerd Font`, and a live Rofi theme switcher (**Gruvbox Dark** & **Tokyo Night**).

## Stack

- **WM / Compositor**: Hyprland (modular Lua config) + UWSM
- **Bar**: Waybar (minimalist top bar, Japanese kanji workspaces, MPRIS, todo counter, Gruvbox/Tokyo Night calendar)
- **Menus**: Rofi (app launcher, keybinding cheatsheet, sharp uncropped wallpaper picker, 5-action power menu, live theme switcher)
- **Wallpaper**: `awww` (per-theme wallpaper folders + random transitions)
- **Terminal & Shell**: Kitty + Zsh + Powerlevel10k + Neofetch (Kitty image backend)
- **Editor & Files**: Neovim (`lazy.nvim`, live theme-synced colorscheme & `lualine`), Ranger (`bat` previews + `ranger_devicons`), `imv`
- **Desktop Extras**: Floating zero-UI Vim todo window (`~/todo-list.md`), Fcitx5 + Bamboo IME, GTK3/GTK4 + fontconfig

## Keybindings

| Keybind | Action |
|---|---|
| `SUPER + RETURN` | Terminal (`kitty`) |
| `SUPER + E` | File manager (`ranger`) |
| `SUPER + SPACE` | App launcher (`rofi`) |
| `SUPER + T` | Wallpaper changer (`rofi`) |
| `SUPER + SHIFT + T` | Theme switcher (`rofi`) |
| `SUPER + N` | Toggle floating todo list |
| `SUPER + /` | Keybinding cheatsheet (`rofi`) |
| `SUPER + W` | Close active window |
| `SUPER + SHIFT + Q` | Power menu (`rofi`) |
| `SUPER + H/J/K/L` | Focus window |
| `SUPER + SHIFT + H/J/K/L` | Move window |
| `SUPER + 1-9, 0` | Switch workspace 1–10 |

## Structure

```text
dotfiles/
├── config/          # Symlinked into ~/.config/
│   ├── hypr/        # Hyprland Lua configs & scripts (theme, wallpaper, power, keybinds, todo)
│   ├── waybar/      # Waybar layout, styles, and custom scripts
│   ├── rofi/        # Rofi configs & themes (launcher, cheatsheet, wallpaper, power, theme)
│   ├── kitty/       # Kitty terminal config & synced color.conf
│   ├── nvim/        # Neovim lazy.nvim setup (live theme + lualine sync)
│   ├── themes/      # JSON palettes (gruvbox.json, tokyonight.json)
│   ├── ranger/      # Ranger file manager config & bat scope
│   ├── imv/         # Image viewer config
│   ├── neofetch/    # Neofetch config
│   ├── uwsm/        # UWSM Hyprland environment (NVIDIA MUX setup)
│   ├── gtk-3.0/     # GTK3 dark settings & live theme overrides
│   ├── gtk-4.0/     # GTK4 dark settings & live theme overrides
│   ├── fontconfig/  # RGB subpixel font rendering
│   └── fcitx5/      # Fcitx5 + Bamboo IME config
├── home/            # Symlinked into ~/ (.zshrc, .p10k.zsh)
├── local/           # Symlinked into ~/.local/ (patched neofetch, wallpapers & assets)
├── packages.txt     # Arch package list
└── install.sh       # Idempotent symlink & plugin installer
```

## Install (Fresh Arch System)

1. Install packages from `packages.txt`:
   ```bash
   grep -vE '^\s*(#|$)' packages.txt | xargs sudo pacman -S --needed
   ```
2. Clone and link dotfiles:
   ```bash
   git clone https://github.com/leint0708/dotfiles.git ~/dotfiles
   cd ~/dotfiles
   ./install.sh
   ```
3. Switch theme anytime via **`SUPER + SHIFT + T`** or:
   ```bash
   ~/.config/hypr/scripts/theme-switcher.py --apply tokyonight
   ```

## Guides & Setup Logs

- [CachyOS Install Guide](CACHYOS_INSTALL.md)
- [Hyprland Rice Setup Conversation](docs/conversations/hyprland-setup.md)
- [Neovim Setup Conversation](docs/conversations/neovim-setup.md)
