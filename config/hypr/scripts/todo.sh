#!/usr/bin/env bash
set -euo pipefail

# Toggle floating ~/todo-list.md window
if pgrep -f "kitty --class floating-todo" >/dev/null 2>&1; then
    pkill -f "kitty --class floating-todo"
    exit 0
fi

touch "$HOME/todo-list.md"

exec kitty \
    --class floating-todo \
    --title "Todo" \
    -o window_padding_width=18 \
    -o tab_bar_style=hidden \
    -o confirm_os_window_close=0 \
    -e nvim --clean -u "$HOME/.config/hypr/scripts/todo-nvim.lua" "$HOME/todo-list.md"
