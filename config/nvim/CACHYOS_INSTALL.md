# Installing This Neovim Config on CachyOS

CachyOS is Arch-based and includes `pacman` and `paru` out of the box.

## 1. Install Dependencies

Install core packages via `pacman`:

```bash
sudo pacman -S --needed \
  neovim git curl tar gzip unzip wget base-devel \
  ripgrep fd lazygit tree-sitter-cli stylua \
  imagemagick wl-clipboard \
  nodejs npm python python-pip luarocks
```

Install the Nerd Font via `paru`:

```bash
paru -S --needed otf-geist-mono-nerd
```

> **Terminal note:** For full-color `real-icons.nvim` file icons, use **Kitty** or **Ghostty** (Kitty Graphics Protocol). Other terminals automatically fall back to `mini.icons`.

## 2. Clone the Configuration

```bash
# Optional: back up any existing Neovim config
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null || true

git clone https://github.com/leint0708/nvim.git ~/.config/nvim
```

## 3. First Launch

```bash
nvim
```

On first launch, everything bootstraps automatically:

- **`lazy.nvim`** clones and builds all plugins (including `real-icons.nvim` Material Icon Theme).
- **`nvim-treesitter`** compiles parsers (`lua`, `javascript`, `html`, `css`, `cpp`, `c`, `regex`, `bash`, `yaml`).
- **`mason-tool-installer`** installs LSP servers (`lua_ls`, `clangd`, `html`, `cssls`, `emmet_language_server`) and formatters (`prettier`, `stylua`, `clang-format`).
- **`blink.cmp`** downloads its prebuilt Rust fuzzy matching binary.

## 4. Verify Installation

After plugins and Mason tools finish installing, restart `nvim` and run:

```vim
:checkhealth
```

If any step was interrupted during first launch, you can trigger it manually:

```vim
:Lazy sync
:MasonToolsInstall
:RealIcons install
```
