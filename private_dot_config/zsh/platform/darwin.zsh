# macOS-specific shell tweaks.

# OrbStack CLI 与 Zsh 补全（如已安装）。
[ -f "$HOME/.orbstack/shell/init.zsh" ] && source "$HOME/.orbstack/shell/init.zsh"

# Ghostty 快捷键速查快捷入口（复用统一手册 ~/.config/zsh/cheatsheet.md）。
gkeys() {
  if [ $# -gt 0 ]; then
    dh "$@"
  else
    dh ghostty
  fi
}
