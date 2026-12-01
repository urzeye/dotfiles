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

  local arg target name err
  local -a err_lines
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

    if err="$(xattr -r -d com.apple.quarantine "$target" 2>&1)"; then
      echo "已放行: $target"
      continue
    fi

    if [[ "$err" == *"Permission denied"* ]]; then
      if sudo -n true 2>/dev/null || sudo -v; then
        if err="$(sudo xattr -r -d com.apple.quarantine "$target" 2>&1)"; then
          echo "已放行 (sudo): $target"
          continue
        fi
      else
        rc=1
        continue
      fi
    fi

    rc=1
    if [[ "$err" == *"Operation not permitted"* ]]; then
      echo "fixapp: 无法放行 '$target'（被 macOS 系统策略拦截: Operation not permitted）" >&2
      echo "提示:" >&2
      echo "  1. 若为已签名/公证的正常应用，可直接双击打开，或在「系统设置 → 隐私与安全性」底部点「仍要打开」" >&2
      echo "  2. 若需由终端移除隔离属性，请在「系统设置 → 隐私与安全性 → App 管理」（或「完全磁盘访问权限」）中允许当前终端，彻底退出并重启终端后重试" >&2
    else
      err_lines=("${(@f)err}")
      echo "fixapp: 放行失败 '$target':" >&2
      printf '  %s\n' "${err_lines[@]:0:5}" >&2
      if (( ${#err_lines[@]} > 5 )); then
        echo "  ...（共 ${#err_lines[@]} 条错误，已省略其余 $(( ${#err_lines[@]} - 5 )) 条）" >&2
      fi
    fi
  done

  return $rc
}

# 刷新 macOS DNS 缓存（修改 /etc/hosts 或切换网络后生效）。
flushdns() {
  sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder && echo "DNS 缓存已刷新。"
}

# 跳转到当前 Finder 最前端窗口所在的目录。
cdf() {
  local dir
  dir="$(osascript -e 'tell application "Finder" to if (count of Finder windows) > 0 then get POSIX path of (target of front Finder window as alias)' 2>/dev/null)"
  if [ -n "$dir" ]; then
    cd -- "$dir" || return 1
    pwd
  else
    echo "未检测到已打开的 Finder 窗口。" >&2
    return 1
  fi
}
