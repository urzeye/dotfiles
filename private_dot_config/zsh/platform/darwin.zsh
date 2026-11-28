# macOS-specific shell tweaks.

# OrbStack CLI 与 Zsh 补全（如已安装）。
[ -f "$HOME/.orbstack/shell/init.zsh" ] && source "$HOME/.orbstack/shell/init.zsh"

# 查看或按关键词搜索 Ghostty 快捷键速查文档。
gkeys() {
  local doc="$HOME/.config/ghostty/keybinds.md"
  local width="${COLUMNS:-100}"
  (( width > 120 )) && width=120
  [ -f "$doc" ] || { echo "未找到 $doc，先运行 'chezmoi apply'。"; return 1; }

  if [ $# -gt 0 ]; then
    if command -v rg >/dev/null 2>&1; then
      rg --smart-case --color=always -- "$*" "$doc"
    else
      grep -i -- "$*" "$doc"
    fi
  elif command -v glow >/dev/null 2>&1; then
    if [ -t 1 ]; then
      glow -p -w "$width" "$doc"
    else
      glow -w "$width" "$doc"
    fi
  elif command -v bat >/dev/null 2>&1; then
    bat --style=plain --language=markdown "$doc"
  else
    cat "$doc"
  fi
}
