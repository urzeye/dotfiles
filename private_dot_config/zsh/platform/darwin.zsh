# macOS-specific shell tweaks.

alias jb='open -a "JetBrains Toolbox"'

# 查看或按关键词搜索 Ghostty 快捷键速查文档。
gkeys() {
  local doc="$HOME/.config/ghostty/keybinds.md"
  [ -f "$doc" ] || { echo "未找到 $doc，先运行 'chezmoi apply'。"; return 1; }

  if [ $# -gt 0 ]; then
    if command -v rg >/dev/null 2>&1; then
      rg --smart-case --color=always -- "$*" "$doc"
    else
      grep -i -- "$*" "$doc"
    fi
  elif command -v bat >/dev/null 2>&1; then
    bat --style=plain --language=markdown "$doc"
  else
    cat "$doc"
  fi
}
