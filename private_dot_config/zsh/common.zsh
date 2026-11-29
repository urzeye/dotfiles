# Shared shell configuration for macOS and Linux.

# --- Environment ---
# FZF intentionally skips large/generated directories to keep searches fast in
# monorepos and full-stack projects.
export FZF_FD_EXCLUDES='--exclude .git --exclude node_modules --exclude .venv --exclude venv --exclude dist --exclude build --exclude target --exclude coverage --exclude .idea --exclude .next --exclude .nuxt --exclude .turbo --exclude .gradle'
export FZF_DEFAULT_COMMAND="fd --type f --strip-cwd-prefix --hidden --follow $FZF_FD_EXCLUDES"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type d --hidden --follow $FZF_FD_EXCLUDES"

# Keep the global layout generic; file previews are enabled only in file-picking
# commands so branch/history/process pickers stay clean.
export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:500 {}' --preview-window=right:60%"

# --- Aliases ---
# Better defaults for everyday terminal commands.
alias ls='eza --icons --git --group-directories-first'
alias ll='eza -lh --icons --git --group-directories-first'
alias la='eza -a --icons --git'
alias lt='eza --tree --icons --level=2'
alias cat='bat'
alias rg='rg --smart-case'    # 不覆写 grep/find，避免粘贴 POSIX 命令报错
alias du='du -h'
alias df='df -h'
alias jqp='jq -C -S'

# High-frequency Git shortcuts that still make sense even with lazygit.
alias lg='lazygit'
alias lssh='lazyssh'
alias gst='git status'        # gst = git status
alias gd='git diff'           # gd  = git diff
alias gds='git diff --staged' # gds = git diff staged
alias gsw='git switch'        # gsw = git switch
alias gswc='git switch -c'    # gswc = git switch -c (new branch)
alias gcm='git commit -m'     # gcm = git commit message
alias gcan='git commit --amend --no-edit'
alias gundo='git reset --soft HEAD~1'
alias grs='git restore'       # grs = git restore
alias gp='git push'           # gp = git push
alias gpf='git push --force-with-lease'
alias gl='git pull'           # gl = git pull
alias glg="git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"

# Java / Maven workflow.
alias mc='mvn clean'
alias mi='mvn install'
alias mcp='mvn clean package -DskipTests'   # mcp = clean + package, skip tests
alias mdt='mvn dependency:tree'
alias mist='mvn install -DskipTests'        # mist = install skip tests

# Node / pnpm workflow.
alias ni='pnpm install'
alias ns='pnpm start'
alias nd='pnpm dev'
alias nb='pnpm build'

# Mise and navigation helpers.
alias m='mise'
alias mr='MISE_TASK_TIMINGS=0 mise run -o keep-order'  # mr = readable task output
alias v='mise ls --current'       # v = view current tools
alias mw='mise watch'
alias ..='z ..'
alias ...='z ../..'
alias fh='history | fzf'          # fh = fuzzy history

# --- Functions ---
# Search files with fd + fzf, then open the selected file in the current editor.
fe() {
  local file
  file=$(eval "$FZF_DEFAULT_COMMAND" | fzf --query="$1" --select-1 --exit-0 --preview 'bat --color=always --style=numbers --line-range=:500 {}' --preview-window=right:60%)
  [ -n "$file" ] && ${EDITOR:-vim} "$file"
}

# Jump across large projects by fuzzy-selecting a directory.
fcd() {
  local dir
  dir=$(eval "$FZF_ALT_C_COMMAND" | fzf --query="$1" --select-1 --exit-0)
  [ -n "$dir" ] && cd "$dir"
}

# Interactively choose one or more processes and terminate them.
fkill() {
  local pid
  pid=$(ps -ef | sed 1d | fzf -m | awk '{print $2}')
  if [ -n "$pid" ]; then
    echo "$pid" | xargs kill -"${1:-9}"
  fi
}

# Preview git history, then open the full diff of the selected commit.
fgh() {
  git log --oneline --color=always | fzf --ansi --preview 'git show --color=always {1}' | awk '{print $1}' | xargs -I {} git show {}
}

# Pick a local or remote branch and switch to it with git switch.
fco() {
  local branch
  branch=$(git branch --all | grep -v "[*]" | fzf +m) &&
  git switch -- "$(echo "$branch" | sed "s/.* //" | sed "s#remotes/[^/]*/##")"
}

# Detect the repository's default branch (origin/HEAD -> main -> master).
_git_default_branch() {
  local ref
  ref=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null) && {
    printf '%s\n' "${ref#origin/}"
    return 0
  }
  for ref in main master; do
    if git show-ref --verify --quiet "refs/heads/$ref"; then
      printf '%s\n' "$ref"
      return 0
    fi
  done
  return 1
}

# Switch to the default branch (main/master) and pull latest changes.
gsm() {
  local base
  git rev-parse --git-dir >/dev/null 2>&1 || { echo 'Not a git repository.'; return 1; }
  base=$(_git_default_branch) || { echo 'Could not detect default branch (main/master).'; return 1; }
  git switch "$base" && git pull
}

# Fetch and track a remote branch: `gswt feat/foo` or `gswt origin/feat/foo`.
gswt() {
  local input="$1" remote="origin" branch
  git rev-parse --git-dir >/dev/null 2>&1 || { echo 'Not a git repository.'; return 1; }
  [ -n "$input" ] || { echo 'usage: gswt [remote/]<branch>'; return 1; }

  if [[ "$input" == */* ]] && git remote | grep -Fxq "${input%%/*}"; then
    remote="${input%%/*}"
    branch="${input#*/}"
  else
    branch="$input"
  fi

  git fetch "$remote" "$branch" || return 1
  if git show-ref --verify --quiet "refs/heads/$branch"; then
    git switch "$branch"
  else
    git switch --track "$remote/$branch"
  fi
}

# Fetch origin and rebase the current branch onto the latest default branch.
gsync() {
  local base
  git rev-parse --git-dir >/dev/null 2>&1 || { echo 'Not a git repository.'; return 1; }
  base="${1:-$(_git_default_branch)}" || { echo 'Could not detect default branch (main/master).'; return 1; }
  git fetch --prune origin && git rebase "origin/$base"
}

# Delete local branches that are already merged into a base branch.
# Git's --merged only catches ancestry-based merges, so we also use `gh` to
# pick up squash-merged PR branches when it's available.
gbc() {
  local base_branch="${1:-$(_git_default_branch 2>/dev/null || echo main)}"
  local current_branch
  local branch
  local -a merged_branches squash_merged_branches
  local -A seen_branches

  git rev-parse --git-dir >/dev/null 2>&1 || { echo 'Not a git repository.'; return 1; }
  git show-ref --verify --quiet "refs/heads/$base_branch" || {
    echo "Local branch '$base_branch' not found."
    return 1
  }

  current_branch=$(git branch --show-current)

  for branch in "${(@f)$(git for-each-ref --format='%(refname:short)' refs/heads --merged "$base_branch")}"; do
    [[ -z "$branch" ]] && continue
    [[ "$branch" == main || "$branch" == master || "$branch" == "$base_branch" ]] && continue
    [[ -n "$current_branch" && "$branch" == "$current_branch" ]] && continue

    if (( ! ${+seen_branches[$branch]} )); then
      seen_branches[$branch]=1
      merged_branches+=("$branch")
    fi
  done

  if command -v gh >/dev/null 2>&1; then
    for branch in "${(@f)$(gh pr list --state merged --base "$base_branch" --limit 1000 --json headRefName --jq '.[].headRefName' 2>/dev/null)}"; do
      [[ -z "$branch" ]] && continue
      [[ "$branch" == main || "$branch" == master || "$branch" == "$base_branch" ]] && continue
      [[ -n "$current_branch" && "$branch" == "$current_branch" ]] && continue
      git show-ref --verify --quiet "refs/heads/$branch" || continue

      if (( ! ${+seen_branches[$branch]} )); then
        seen_branches[$branch]=1
        squash_merged_branches+=("$branch")
      fi
    done
  fi

  if (( ${#merged_branches[@]} == 0 && ${#squash_merged_branches[@]} == 0 )); then
    echo "No local branches merged into '$base_branch' to delete."
    return 0
  fi

  if (( ${#merged_branches[@]} > 0 )); then
    echo "Deleting local branches merged into '$base_branch':"
    printf '  %s\n' "${merged_branches[@]}"
    git branch -d -- "${merged_branches[@]}"
  fi

  if (( ${#squash_merged_branches[@]} > 0 )); then
    echo "Force deleting squash-merged PR branches into '$base_branch':"
    printf '  %s\n' "${squash_merged_branches[@]}"
    git branch -D -- "${squash_merged_branches[@]}"
  fi
}

# Use the writable local SSH config so lazyssh changes survive chezmoi apply.
lazyssh() {
  local root_config_path="$HOME/.ssh/config"
  local managed_config_path="$HOME/.ssh/config.local"

  if ! whence -p lazyssh >/dev/null 2>&1; then
    echo "lazyssh 未安装。先运行 'mr setup'。"
    return 1
  fi

  if [ ! -f "$root_config_path" ]; then
    echo "~/.ssh/config 不存在。先运行 'chezmoi apply'。"
    return 1
  fi

  if [ ! -f "$managed_config_path" ]; then
    mkdir -p "$HOME/.ssh" "$HOME/.ssh/config.d"
    chmod 700 "$HOME/.ssh"
    cat > "$managed_config_path" <<'EOF'
# Managed by you and lazyssh (not tracked by chezmoi).
# Add personal SSH hosts below, or manage them with `lazyssh`.
EOF
    chmod 600 "$managed_config_path"
  fi

  command lazyssh \
    --sshconfig "$root_config_path" \
    --managed-mode \
    --managed-sshconfig "$managed_config_path" \
    "$@"
}

# wx = watch exec, rerun the full command whenever files change.
wx() {
  command -v watchexec >/dev/null 2>&1 || { echo 'watchexec is not installed'; return 1; }
  watchexec -r -- "$@"
}

# wxe = watch exec by extension, useful when only certain file types matter.
wxe() {
  command -v watchexec >/dev/null 2>&1 || { echo 'watchexec is not installed'; return 1; }
  local exts="$1"
  shift
  if [ -z "$exts" ] || [ $# -eq 0 ]; then echo 'usage: wxe <exts> <command...>'; return 1; fi
  watchexec -r -e "$exts" -- "$@"
}

# Create a directory (including parents) and cd into it.
mkcd() {
  [ $# -eq 1 ] || { echo 'usage: mkcd <dir>'; return 1; }
  mkdir -p -- "$1" && cd -- "$1"
}

# Copy the current working directory path to the clipboard.
cpwd() {
  local dir="$PWD"
  if command -v pbcopy >/dev/null 2>&1; then
    printf '%s' "$dir" | pbcopy
  elif command -v wl-copy >/dev/null 2>&1; then
    printf '%s' "$dir" | wl-copy
  elif command -v xclip >/dev/null 2>&1; then
    printf '%s' "$dir" | xclip -selection clipboard
  elif command -v xsel >/dev/null 2>&1; then
    printf '%s' "$dir" | xsel --clipboard --input
  else
    echo "未找到剪贴板工具（pbcopy / wl-copy / xclip / xsel）。" >&2
    return 1
  fi
  echo "已复制: $dir"
}

# List macOS listening TCP sockets (including root-owned processes) without sudo.
# Outputs tab-separated fields: proto, address, pid, process.
_darwin_tcp_listen() {
  local target_port="${1:-}"
  netstat -anv -p tcp 2>/dev/null | awk -v target="$target_port" '
    $6 == "LISTEN" {
      addr = $4
      if (!match(addr, /\.[0-9]+$/)) next
      lport = substr(addr, RSTART + 1)
      if (target != "" && lport != target) next
      host = substr(addr, 1, RSTART - 1)
      if (index(host, ":") > 0) host = "[" host "]"

      proc_pid = $11
      for (i = 12; i <= NF - 8; i++) proc_pid = proc_pid " " $i

      if (match(proc_pid, /:[0-9]+$/)) {
        proc = substr(proc_pid, 1, RSTART - 1)
        pid = substr(proc_pid, RSTART + 1)
      } else {
        proc = "-"
        pid = proc_pid
      }

      printf "%s\t%s:%s\t%s\t%s\n", $1, host, lport, pid, proc
    }
  '
}

_format_darwin_tcp_listen() {
  awk -F'\t' '
    BEGIN { printf "%-6s %-28s %-8s %s\n", "PROTO", "ADDRESS", "PID", "PROCESS" }
    { printf "%-6s %-28s %-8s %s\n", $1, $2, $3, $4 }
  '
}

# Inspect listening TCP ports: `port` (all) or `port <number>`.
port() {
  local p="${1:-}"
  if [ -n "$p" ]; then
    [[ "$p" == <-> ]] || { echo 'usage: port [port_number]'; return 1; }
  fi

  if [[ "$OSTYPE" == darwin* ]] && command -v netstat >/dev/null 2>&1; then
    local rows
    rows="$(_darwin_tcp_listen "$p")"
    if [ -z "$rows" ]; then
      if [ -n "$p" ]; then
        echo "端口 $p 未被监听。"
      else
        echo "当前无监听中的 TCP 端口。"
      fi
      return 1
    fi
    printf '%s\n' "$rows" | _format_darwin_tcp_listen
    return 0
  fi

  if [ -z "$p" ]; then
    if command -v ss >/dev/null 2>&1; then
      ss -tlnp
    elif command -v lsof >/dev/null 2>&1; then
      lsof -nP -iTCP -sTCP:LISTEN
    else
      echo '需要 ss 或 lsof。' >&2
      return 1
    fi
  else
    if command -v ss >/dev/null 2>&1; then
      ss -tlnp "sport = :$p"
    elif command -v lsof >/dev/null 2>&1; then
      lsof -nP -iTCP:"$p" -sTCP:LISTEN
    else
      echo '需要 ss 或 lsof。' >&2
      return 1
    fi
  fi
}

# Terminate process(es) listening on a TCP port: `killport <port> [signal]`.
killport() {
  local p="${1:-}"
  local sig="${2:-9}"
  [[ "$p" == <-> ]] || { echo 'usage: killport <port_number> [signal]'; return 1; }

  local -a pids
  if [[ "$OSTYPE" == darwin* ]] && command -v netstat >/dev/null 2>&1; then
    local rows
    rows="$(_darwin_tcp_listen "$p")"
    if [ -z "$rows" ]; then
      echo "端口 $p 未被监听。"
      return 1
    fi

    printf '%s\n' "$rows" | _format_darwin_tcp_listen
    pids=("${(@f)$(printf '%s\n' "$rows" | awk -F'\t' '$3 ~ /^[0-9]+$/ { print $3 }' | sort -u)}")
    if (( ${#pids[@]} == 0 )) || [ -z "${pids[1]}" ]; then
      echo "无法获取端口 $p 对应的进程 PID。" >&2
      return 1
    fi
  else
    if ! command -v lsof >/dev/null 2>&1; then
      echo 'killport 需要 lsof。' >&2
      return 1
    fi
    pids=("${(@f)$(lsof -nP -t -iTCP:"$p" -sTCP:LISTEN 2>/dev/null | sort -u)}")
    if (( ${#pids[@]} == 0 )) || [ -z "${pids[1]}" ]; then
      echo "端口 $p 未被监听。"
      return 1
    fi
    lsof -nP -iTCP:"$p" -sTCP:LISTEN
  fi

  kill -"$sig" "${pids[@]}" 2>/dev/null || sudo kill -"$sig" "${pids[@]}"
}

# Extract common archive formats without memorizing flags.
extract() {
  [ $# -ge 1 ] || { echo 'usage: extract <archive...>'; return 1; }

  local file rc=0
  for file in "$@"; do
    if [ ! -f "$file" ]; then
      echo "extract: 文件不存在 '$file'" >&2
      rc=1
      continue
    fi

    case "${file:l}" in
      *.tar.bz2|*.tbz2)  tar xjf "$file" ;;
      *.tar.gz|*.tgz)    tar xzf "$file" ;;
      *.tar.xz|*.txz)    tar xJf "$file" ;;
      *.tar.zst|*.tzst)  tar --zstd -xf "$file" ;;
      *.tar)             tar xf "$file" ;;
      *.bz2)             bunzip2 -k "$file" ;;
      *.gz)              gunzip -k "$file" ;;
      *.xz)              unxz -k "$file" ;;
      *.zst)             zstd -d "$file" ;;
      *.zip|*.jar|*.war) unzip "$file" ;;
      *.7z)              7z x "$file" ;;
      *.rar)             unrar x "$file" ;;
      *)
        echo "extract: 不支持的格式 '$file'" >&2
        rc=1
        ;;
    esac || rc=1
  done
  return $rc
}

# Enable terminal proxy for the current shell:
# `proxy` (auto-detect macOS system proxy or fallback 7890), `proxy 7897`,
# `proxy socks5://127.0.0.1:1080`, or `proxy status`.
proxy() {
  if [[ "${1:-}" == "status" ]]; then
    if [ -n "${http_proxy:-}${https_proxy:-}${all_proxy:-}" ]; then
      printf 'http_proxy=%s\nhttps_proxy=%s\nall_proxy=%s\n' \
        "${http_proxy:-}" "${https_proxy:-}" "${all_proxy:-}"
    else
      echo "当前终端未启用代理。"
    fi
    return 0
  fi

  local url="${1:-}"
  if [ -z "$url" ]; then
    if [ -n "${DEFAULT_PROXY_URL:-}" ]; then
      url="$DEFAULT_PROXY_URL"
    elif [ -n "${DEFAULT_PROXY_PORT:-}" ]; then
      url="http://127.0.0.1:${DEFAULT_PROXY_PORT}"
    elif [[ "$OSTYPE" == darwin* ]] && command -v scutil >/dev/null 2>&1; then
      local sys_proxy
      sys_proxy="$(scutil --proxy 2>/dev/null | awk '
        /HTTPEnable : 1/ { hen=1 }
        /HTTPProxy :/ { hh=$3 }
        /HTTPPort :/ { hp=$3 }
        /SOCKSEnable : 1/ { sen=1 }
        /SOCKSProxy :/ { sh=$3 }
        /SOCKSPort :/ { sp=$3 }
        END {
          if (hen && hh != "" && hp != "") printf "http://%s:%s", hh, hp
          else if (sen && sh != "" && sp != "") printf "socks5://%s:%s", sh, sp
        }
      ')"
      url="${sys_proxy:-http://127.0.0.1:7890}"
    else
      url="http://127.0.0.1:7890"
    fi
  elif [[ "$url" == <-> ]]; then
    url="http://127.0.0.1:${url}"
  elif [[ "$url" != *://* ]]; then
    url="http://${url}"
  fi

  export http_proxy="$url" https_proxy="$url" all_proxy="$url"
  export HTTP_PROXY="$url" HTTPS_PROXY="$url" ALL_PROXY="$url"
  if [ -z "${no_proxy:-}" ]; then
    export no_proxy="localhost,127.0.0.1,::1,.local"
    export NO_PROXY="$no_proxy"
  fi
  echo "终端代理已开启: $url"
}

# Disable terminal proxy for the current shell.
unproxy() {
  unset http_proxy https_proxy all_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY
  echo "终端代理已关闭。"
}

# Show local LAN IP and public egress IP.
myip() {
  local lan="" pub="" iface=""

  if [[ "$OSTYPE" == darwin* ]]; then
    iface="$(route -n get default 2>/dev/null | awk '/interface:/{print $2; exit}')"
    [ -n "$iface" ] && lan="$(ipconfig getifaddr "$iface" 2>/dev/null)"
    [ -z "$lan" ] && lan="$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null)"
  elif command -v hostname >/dev/null 2>&1; then
    lan="$(hostname -I 2>/dev/null | awk '{print $1}')"
  fi

  if command -v curl >/dev/null 2>&1; then
    pub="$(curl -fsSL --max-time 3 https://api.ipify.org 2>/dev/null || curl -fsSL --max-time 3 https://ifconfig.me/ip 2>/dev/null)"
  fi

  printf 'Local : %s\n' "${lan:-unavailable}"
  printf 'Public: %s\n' "${pub:-unavailable}"
}

# dh = dotfiles help: view full cheatsheet, a section (`dh vim`, `dh surround`), or search (`dh 书签`).
dh() {
  local doc="$HOME/.config/zsh/cheatsheet.md"
  local query="$*"
  local section
  local lines
  local width="${COLUMNS:-100}"
  (( width > 120 )) && width=120

  [ -f "$doc" ] || { echo "未找到 $doc，先运行 'chezmoi apply'。"; return 1; }

  _dh_render() {
    local use_pager="$1"
    shift
    if command -v glow >/dev/null 2>&1; then
      if [ "$use_pager" = "1" ] && [ -t 1 ]; then
        glow -p -w "$width" "$@"
      else
        glow -w "$width" "$@"
      fi
    elif command -v bat >/dev/null 2>&1; then
      bat --style=plain --language=markdown "$@"
    else
      cat "$@"
    fi
  }

  if [ -z "$query" ]; then
    _dh_render 1 "$doc"
  else
    # 1) Match H2 section (`## `), e.g. `dh vscode`, `dh vim`
    section="$(awk -v q="$query" '
      BEGIN { lq = tolower(q); show = 0 }
      /^## / { show = (index(tolower($0), lq) > 0) }
      show { print }
    ' "$doc")"

    # 2) Match H3 subsection (`### `), e.g. `dh surround`, `dh 分屏`
    if [ -z "$section" ]; then
      section="$(awk -v q="$query" '
        BEGIN { lq = tolower(q); show = 0; h2 = ""; h2_out = 0 }
        /^## / { show = 0; h2 = $0; h2_out = 0; next }
        /^---$/ { show = 0; next }
        /^### / {
          show = (index(tolower($0), lq) > 0)
          if (show) {
            if (h2 != "" && !h2_out) { print h2 "\n"; h2_out = 1 }
          }
        }
        show { print }
      ' "$doc")"
    fi

    # 3) Full-text keyword search while keeping headings, table headers & code fences valid for glow
    if [ -z "$section" ]; then
      section="$(awk -v q="$query" '
        function emit_headings() {
          if (h2 != "" && !h2_out) {
            if (printed) print ""
            print h2
            h2_out = 1; printed = 1
          }
          if (h3 != "" && !h3_out) {
            print ""
            print h3
            h3_out = 1; printed = 1
          }
        }
        function close_code() {
          if (code_out) { print "```"; code_out = 0 }
        }
        BEGIN {
          lq = tolower(q)
          h2 = ""; h3 = ""; h2_out = 0; h3_out = 0
          in_table = 0; tbl_hdr = ""; tbl_sep = ""; tbl_out = 0
          in_code = 0; code_open = ""; code_out = 0
          printed = 0
        }
        /^```/ {
          if (!in_code) {
            in_code = 1; code_open = $0; code_out = 0
            in_table = 0; tbl_hdr = ""; tbl_sep = ""; tbl_out = 0
          } else {
            close_code(); in_code = 0; code_open = ""
          }
          next
        }
        in_code {
          if (index(tolower($0), lq) > 0) {
            emit_headings()
            if (!code_out) { print ""; print code_open; code_out = 1 }
            print $0
          }
          next
        }
        /^## / {
          h2 = $0; h3 = ""; h2_out = 0; h3_out = 0
          in_table = 0; tbl_hdr = ""; tbl_sep = ""; tbl_out = 0
          next
        }
        h2 == "" { next }
        /^### / {
          h3 = $0; h3_out = 0
          in_table = 0; tbl_hdr = ""; tbl_sep = ""; tbl_out = 0
          next
        }
        /^---$/ || /^[[:space:]]*$/ {
          in_table = 0; tbl_hdr = ""; tbl_sep = ""; tbl_out = 0
          next
        }
        /^\|/ {
          if (!in_table && tbl_hdr == "") {
            tbl_hdr = $0
            next
          }
          if (!in_table && $0 ~ /^\|[[:space:]:|-]+\|$/ && index($0, "-") > 0) {
            tbl_sep = $0; in_table = 1; tbl_out = 0
            next
          }
          if (in_table && index(tolower($0), lq) > 0) {
            emit_headings()
            if (!tbl_out) {
              print ""
              print tbl_hdr
              print tbl_sep
              tbl_out = 1
            }
            print $0
          }
          next
        }
        {
          in_table = 0; tbl_hdr = ""; tbl_sep = ""; tbl_out = 0
          if (index(tolower($0), lq) > 0) {
            emit_headings()
            print ""
            print $0
          }
        }
        END { close_code() }
      ' "$doc")"
    fi

    if [ -n "$section" ]; then
      lines="$(printf '%s\n' "$section" | wc -l)"
      if (( lines > 35 )); then
        printf '%s\n' "$section" | _dh_render 1 -
      else
        printf '%s\n' "$section" | _dh_render 0 -
      fi
    else
      echo "未找到匹配：$query"
      unfunction _dh_render 2>/dev/null || true
      return 1
    fi
  fi

  unfunction _dh_render 2>/dev/null || true
}
