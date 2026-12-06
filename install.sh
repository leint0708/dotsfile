#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="${HOME}/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
backed_up=0

link_item() {
    local src="$1"
    local dst="$2"

    mkdir -p "$(dirname "$dst")"

    if [[ -L "$dst" && "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]]; then
        printf '[ok]     %s\n' "$dst"
        return
    fi

    if [[ -e "$dst" || -L "$dst" ]]; then
        mkdir -p "$BACKUP_DIR"
        mv "$dst" "$BACKUP_DIR/"
        backed_up=1
        printf '[backup] %s -> %s/\n' "$dst" "$BACKUP_DIR"
    fi

    ln -s "$src" "$dst"
    printf '[link]   %s -> %s\n' "$dst" "$src"
}

echo "==> Linking ~/.config entries"
for dir in fcitx5 fontconfig gtk-3.0 gtk-4.0 hypr imv kitty neofetch nvim ranger rofi themes uwsm waybar; do
    link_item "${REPO_DIR}/config/${dir}" "${HOME}/.config/${dir}"
done

echo "==> Linking home dotfiles & local assets"
link_item "${REPO_DIR}/home/.zshrc" "${HOME}/.zshrc"
link_item "${REPO_DIR}/home/.p10k.zsh" "${HOME}/.p10k.zsh"
link_item "${REPO_DIR}/local/bin/neofetch" "${HOME}/.local/bin/neofetch"
link_item "${REPO_DIR}/local/share/assets" "${HOME}/.local/share/assets"

echo "==> Ensuring script permissions"
chmod +x \
    "${REPO_DIR}/config/hypr/scripts/"* \
    "${REPO_DIR}/config/waybar/scripts/"* \
    "${REPO_DIR}/config/ranger/scope.sh" \
    "${REPO_DIR}/local/bin/neofetch"

echo "==> Bootstrapping Ranger & Zsh plugins (if missing)"
clone_if_missing() {
    local url="$1"
    local dest="$2"
    if [[ ! -d "$dest" ]]; then
        mkdir -p "$(dirname "$dest")"
        git clone --depth=1 "$url" "$dest"
    fi
}

clone_if_missing "https://github.com/alexanderjeurissen/ranger_devicons.git" \
    "${REPO_DIR}/config/ranger/plugins/ranger_devicons"

ZSH_DIR="${HOME}/.local/share/zsh"
clone_if_missing "https://github.com/romkatv/powerlevel10k.git" \
    "${ZSH_DIR}/powerlevel10k"
clone_if_missing "https://github.com/zsh-users/zsh-autosuggestions.git" \
    "${ZSH_DIR}/zsh-autosuggestions"
clone_if_missing "https://github.com/zsh-users/zsh-completions.git" \
    "${ZSH_DIR}/zsh-completions"
clone_if_missing "https://github.com/zsh-users/zsh-syntax-highlighting.git" \
    "${ZSH_DIR}/zsh-syntax-highlighting"
clone_if_missing "https://github.com/zsh-users/zsh-history-substring-search.git" \
    "${ZSH_DIR}/zsh-history-substring-search"
clone_if_missing "https://github.com/Aloxaf/fzf-tab.git" \
    "${ZSH_DIR}/fzf-tab"

if (( backed_up == 1 )); then
    echo "==> Previous configs backed up to: ${BACKUP_DIR}"
fi

echo "==> Done! Reload Hyprland or log in to apply all changes."
