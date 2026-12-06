# Installing Hyprland Dotfiles on CachyOS

CachyOS is Arch-based and includes `pacman` and `paru` out of the box.

## 1. Install Packages

Install the Hyprland rice packages from `packages.txt` (using `paru` so both official repo and AUR packages like `awww`, `fcitx5-bamboo`, and `otf-geist-mono-nerd` install smoothly):

```bash
git clone https://github.com/leint0708/dotsfile.git ~/dotfiles
cd ~/dotfiles
grep -vE '^\s*(#|$)' packages.txt | xargs paru -S --needed
```

Install the extra Neovim tooling packages (LSPs, formatters, TreeSitter CLI, and lazygit):

```bash
sudo pacman -S --needed \
  git curl tar gzip unzip wget base-devel \
  lazygit tree-sitter-cli stylua \
  nodejs npm python-pip luarocks
```

## 2. Link Dotfiles & Bootstrap Plugins

Run the idempotent installer (backs up any existing configs automatically, creates symlinks in `~/.config`, `~`, and `~/.local`, and clones Zsh/Ranger plugins):

```bash
cd ~/dotfiles
./install.sh
```

## 3. Set Zsh as Default Shell

```bash
chsh -s /usr/bin/zsh
```

Log out and back in for the shell change and UWSM environment to take effect.

## 4. Hardware / GPU Check

If your CachyOS machine does **not** use the same NVIDIA MUX setup, review and adjust:

- `~/.config/hypr/variables.lua` (NVIDIA env vars)
- `~/.config/uwsm/env-hyprland` (UWSM environment)
- `~/.config/hypr/misc.lua` (`cursor.no_hardware_cursors`)

## 5. First Launch of Neovim

```bash
nvim
```

On first launch, `lazy.nvim`, `real-icons.nvim` (Material Icon Theme), `nvim-treesitter`, `mason-tool-installer`, and `blink.cmp` bootstrap automatically. Once done, restart Neovim and run `:checkhealth`.

## 6. Switching Themes

Press **`SUPER + SHIFT + T`** in Hyprland, or run:

```bash
~/.config/hypr/scripts/theme-switcher.py --apply gruvbox
~/.config/hypr/scripts/theme-switcher.py --apply tokyonight
```
