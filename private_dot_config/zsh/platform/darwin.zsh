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

# 移除 macOS 应用/文件的 Gatekeeper 隔离属性（修复“应用已损坏，无法打开”提示）。
# 用法：fixapp [应用路径或应用名...]（不传参时用 fzf 从 Applications 选择）
fixapp() {
  if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    echo "用法: fixapp [应用路径或应用名...]"
    echo "示例: fixapp /Applications/Foo.app | fixapp Foo | fixapp（fzf 选择）"
    return 0
  fi

  local -a targets
  if (( $# == 0 )); then
    if ! command -v fzf >/dev/null 2>&1; then
      echo "用法: fixapp <应用路径或应用名> [...]"
      return 1
    fi

    local -a apps=(/Applications/*.app(/N) "$HOME/Applications"/*.app(/N))
    if (( ${#apps[@]} == 0 )); then
      echo "未在 /Applications 或 ~/Applications 中找到应用。"
      return 1
    fi

    local selected
    selected="$(printf '%s\n' "${apps[@]}" | fzf -m --prompt='fixapp> ')" || return 0
    [ -n "$selected" ] || return 0
    targets=("${(@f)selected}")
  else
    targets=("$@")
  fi

  local arg target name
  local rc=0
  for arg in "${targets[@]}"; do
    target="$arg"
    [[ "$target" != "/" ]] && target="${target%/}"

    if [ ! -e "$target" ] && [[ "$target" != */* ]]; then
      name="${target%.app}.app"
      if [ -e "/Applications/$name" ]; then
        target="/Applications/$name"
      elif [ -e "$HOME/Applications/$name" ]; then
        target="$HOME/Applications/$name"
      fi
    fi

    if [ ! -e "$target" ]; then
      echo "fixapp: 未找到 '$arg'" >&2
      rc=1
      continue
    fi

    if xattr -r -d com.apple.quarantine "$target" 2>/dev/null; then
      echo "已放行: $target"
    elif sudo xattr -r -d com.apple.quarantine "$target"; then
      echo "已放行 (sudo): $target"
    else
      rc=1
    fi
  done

  return $rc
}
