# Shell entrypoint managed by chezmoi. ~/.zshrc normalizes PATH and sources
# this file; the rest is split into common + platform layers.
ZSH_CONFIG_DIR="$HOME/.config/zsh"

# --- History & shell options ---
HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS NO_BEEP

_zsh_source_if_exists() {
  [ -f "$1" ] && source "$1"
}

# Search common share locations instead of hard-coding brew-specific paths so
# the same config works on macOS and Linux.
_zsh_source_share_plugin() {
  local plugin_dir="$1"
  local plugin_file="$2"
  local share_dir

  for share_dir in /opt/homebrew/share /usr/local/share /usr/share; do
    if [ -f "$share_dir/$plugin_dir/$plugin_file" ]; then
      source "$share_dir/$plugin_dir/$plugin_file"
      return 0
    fi
  done

  return 1
}

_zsh_source_if_exists "$ZSH_CONFIG_DIR/common.zsh"

case "$OSTYPE" in
  darwin*) _zsh_source_if_exists "$ZSH_CONFIG_DIR/platform/darwin.zsh" ;;
  linux*) _zsh_source_if_exists "$ZSH_CONFIG_DIR/platform/linux.zsh" ;;
esac

# Initialize completion before `mise activate` so mise's hook sees `compdef`
# already loaded and does not run a duplicate `compinit -i` into ~/.zcompdump.
if [[ -o interactive ]]; then
  typeset -U fpath FPATH
  [ -d "$HOME/.local/share/zsh/completions" ] && fpath=("$HOME/.local/share/zsh/completions" $fpath)
  [ -d /opt/homebrew/share/zsh/site-functions ] && fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
  [ -d /usr/local/share/zsh/site-functions ] && fpath=(/usr/local/share/zsh/site-functions $fpath)

  autoload -Uz compinit
  _zcompdump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
  mkdir -p "${_zcompdump:h}"
  _zcompdump_stale=("$_zcompdump"(Nmh+24))
  if [[ ! -f "$_zcompdump" ]] || (( ${#_zcompdump_stale} > 0 )); then
    compinit -d "$_zcompdump"
  else
    compinit -C -d "$_zcompdump"
  fi
  unset _zcompdump _zcompdump_stale
  # Prevent Zsh's built-in _sccs from overriding git-delta's _delta completion.
  [ -f "$HOME/.local/share/zsh/completions/_delta" ] && compdef _delta delta

  zstyle ':completion:*' menu select
  zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
  zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
  zstyle ':completion:*' group-name ''
  zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
  zstyle ':completion:*' use-cache on
  zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"
fi

# Activate mise after compinit (so tool completions reuse it) and before
# interactive integrations (so mise-managed tools like starship/fzf/atuin are on PATH).
if [[ -n "${commands[mise]:-}" ]]; then
  eval "$("${commands[mise]}" activate zsh)"
fi

# Only load ZLE/TTY integrations when attached to a real terminal.
# This keeps automation like `zsh -ic ...` from printing warnings.
if [[ -o interactive ]] && [[ -t 1 ]]; then
  # Explicitly lock ZLE to Emacs mode so EDITOR/VISUAL=vim (exported by mise)
  # does not silently switch Zsh into viins mode and break Ctrl-A/E/K/F/B.
  bindkey -e
  # Restore Delete / Home / End in Emacs keymap (macOS /etc/zshrc may have bound
  # them on viins if EDITOR=vim was inherited, and Linux often leaves them unbound).
  bindkey '^[[3~' delete-char
  bindkey '^[[H' beginning-of-line
  bindkey '^[[F' end-of-line
  bindkey '^[OH' beginning-of-line
  bindkey '^[OF' end-of-line

  # --- Interactive integrations ---
  # Load atuin after fzf so Ctrl-R uses Atuin (unified with inline suggestions),
  # while fzf keeps Ctrl-T (files), Alt-C (dirs), and **<Tab> completion.
  command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"
  command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"
  command -v fzf >/dev/null 2>&1 && source <(fzf --zsh)
  command -v atuin >/dev/null 2>&1 && eval "$(atuin init zsh)"

  _zsh_source_share_plugin zsh-autosuggestions zsh-autosuggestions.zsh
  _zsh_source_share_plugin zsh-syntax-highlighting zsh-syntax-highlighting.zsh
fi

unfunction _zsh_source_if_exists
unfunction _zsh_source_share_plugin
unset ZSH_CONFIG_DIR
