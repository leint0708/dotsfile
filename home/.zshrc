# Environment & PATH (before neofetch so ~/.local/bin/neofetch is found)
export PATH="$HOME/.local/bin:$PATH"
export EDITOR="${EDITOR:-nvim}"

# Run neofetch on interactive terminal startup (above P10k instant prompt to avoid warnings)
_NEOFETCH_VISIBLE=0
if [[ -o interactive && -t 1 ]] && command -v neofetch >/dev/null 2>&1; then
  neofetch
  _NEOFETCH_VISIBLE=1
fi

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# History
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
mkdir -p "${HISTFILE:h}"
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
setopt SHARE_HISTORY
setopt APPEND_HISTORY

# Shell options
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP

# Keybindings (emacs mode + bash word boundaries so Ctrl+Backspace stops at '/')
bindkey -e
autoload -Uz select-word-style
select-word-style bash

bindkey '^[[H'    beginning-of-line
bindkey '^[[F'    end-of-line
bindkey '^[[3~'   delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# Plugins directory
ZSH_PLUGINS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/zsh"

# Extra completions (must be added to fpath before compinit)
if [[ -d "$ZSH_PLUGINS_DIR/zsh-completions/src" ]]; then
  fpath=("$ZSH_PLUGINS_DIR/zsh-completions/src" $fpath)
fi

# Completion system
autoload -Uz compinit bashcompinit
zcompdump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
mkdir -p "${zcompdump:h}"
compinit -d "$zcompdump"
bashcompinit

# NVM (Node Version Manager)
export NVM_DIR="$HOME/.config/nvm"
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
[[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"

# Populate LS_COLORS for colored completions
command -v dircolors >/dev/null 2>&1 && eval "$(dircolors -b)"

zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"

# fzf-tab (must load after compinit and before autosuggestions/syntax-highlighting)
export FZF_DEFAULT_OPTS="--color=bg:#282828,bg+:#3c3836,fg:#ebdbb2,fg+:#fbf1c7,hl:#fabd2f,hl+:#fe8019,pointer:#fe8019,marker:#b8bb26,prompt:#83a598,info:#a89984,border:#504945,header:#8ec07c"
if command -v fzf >/dev/null 2>&1 && [[ -r "$ZSH_PLUGINS_DIR/fzf-tab/fzf-tab.plugin.zsh" ]]; then
  zstyle ':completion:*' menu no
  zstyle ':completion:*:descriptions' format '[%d]'
  source "$ZSH_PLUGINS_DIR/fzf-tab/fzf-tab.plugin.zsh"

  zstyle ':fzf-tab:*' prefix ' '
  zstyle ':fzf-tab:*' switch-group '<' '>'
  zstyle ':fzf-tab:*' fzf-flags --height=50% --border=sharp --pointer='❯' --marker='✓'
  zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always --icons=always "$realpath"'
  zstyle ':fzf-tab:complete:*:*' fzf-preview 'if [[ -d $realpath ]]; then eza -1 --color=always --icons=always "$realpath"; elif [[ -f $realpath ]]; then if command -v bat >/dev/null 2>&1; then bat --color=always --style=plain --line-range=:100 "$realpath"; else head -n 100 "$realpath"; fi; fi'
else
  zstyle ':completion:*' menu select
fi

# Useful aliases
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -lh --icons=auto --group-directories-first --git'
  alias la='eza -lha --icons=auto --group-directories-first --git'
  alias lt='eza --tree --level=2 --icons=auto --group-directories-first'
else
  alias ls='ls --color=auto'
  alias ll='ls -lh --color=auto'
  alias la='ls -lha --color=auto'
fi
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'

# Launch ranger and cd to its last visited directory on exit
r() {
  local tmp="$(mktemp -t ranger-cd.XXXXXX)"
  ranger --choosedir="$tmp" "$@"
  if [[ -f "$tmp" ]]; then
    local dir="$(<"$tmp")"
    rm -f "$tmp"
    [[ -d "$dir" && "$dir" != "$PWD" ]] && cd "$dir"
  fi
}

# Powerlevel10k theme
if [[ -r "$ZSH_PLUGINS_DIR/powerlevel10k/powerlevel10k.zsh-theme" ]]; then
  source "$ZSH_PLUGINS_DIR/powerlevel10k/powerlevel10k.zsh-theme"
fi

# zsh-autosuggestions
if [[ -r "$ZSH_PLUGINS_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  ZSH_AUTOSUGGEST_STRATEGY=(history completion)
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
  ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
  source "$ZSH_PLUGINS_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh"
  bindkey '^ ' autosuggest-accept
fi

# zsh-syntax-highlighting (must be sourced before history-substring-search)
if [[ -r "$ZSH_PLUGINS_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$ZSH_PLUGINS_DIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# zsh-history-substring-search (must be sourced after zsh-syntax-highlighting)
if [[ -r "$ZSH_PLUGINS_DIR/zsh-history-substring-search/zsh-history-substring-search.zsh" ]]; then
  HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND='bg=3,fg=0,bold'
  HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_NOT_FOUND='bg=1,fg=0,bold'
  HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1
  source "$ZSH_PLUGINS_DIR/zsh-history-substring-search/zsh-history-substring-search.zsh"
  bindkey '^[[A' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
  [[ -n "${terminfo[kcuu1]}" ]] && bindkey "${terminfo[kcuu1]}" history-substring-search-up
  [[ -n "${terminfo[kcud1]}" ]] && bindkey "${terminfo[kcud1]}" history-substring-search-down
fi

# Powerlevel10k user configuration (run `p10k configure` anytime to customize)
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Auto-refresh neofetch in open idle shells when theme-switcher.py switches themes
if [[ -o interactive && -t 1 ]]; then
  _NF_PID_DIR="${XDG_RUNTIME_DIR:-/tmp}/zsh-neofetch-pids"
  mkdir -p "$_NF_PID_DIR" 2>/dev/null
  autoload -Uz add-zsh-hook
  _neofetch_track_preexec() {
    case "${1%% *}" in
      neofetch) _NEOFETCH_VISIBLE=1 ;;
      *)        _NEOFETCH_VISIBLE=0 ;;
    esac
  }
  _neofetch_cleanup_pid() {
    rm -f "${_NF_PID_DIR}/$$" 2>/dev/null
  }
  add-zsh-hook preexec _neofetch_track_preexec
  add-zsh-hook zshexit _neofetch_cleanup_pid

  TRAPUSR2() {
    if [[ "${_NEOFETCH_VISIBLE:-0}" -eq 1 && -z "$BUFFER" ]] && zle && command -v neofetch >/dev/null 2>&1; then
      zle -I
      [[ "$TERM" == *kitty* ]] && printf '\033_Ga=d,d=A\033\\'
      printf '\033[H\033[2J\033[3J'
      neofetch
      zle reset-prompt
    fi
  }
  : > "${_NF_PID_DIR}/$$"
fi
