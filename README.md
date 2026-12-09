# dotfiles

个人跨平台（macOS / Linux）开发环境配置仓库。

| 工具 | 职责 | 入口 |
| --- | --- | --- |
| **chezmoi** | 配置文件分发、模板渲染与跨平台隔离 | 仓库根目录 |
| **mise** | 语言运行时、CLI 工具、环境变量与安装任务 | [`~/.config/mise/config.toml`](private_dot_config/mise/config.toml) |
| **Homebrew** | macOS 桌面应用、字体与 zsh 插件 | [`~/.Brewfile`](dot_Brewfile) |
| **Zsh + Starship + Ghostty** | 终端体验、共享别名与快捷键 | [`~/.zshrc`](private_dot_zshrc)、[`~/.config/zsh/`](private_dot_config/zsh/) |

---

## 全新安装

### macOS

一键安装 Homebrew、`chezmoi`、`mise`，应用配置并执行完整环境初始化（含 Java、Rust 与 AI CLI）：

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/urzeye/dotfiles/main/bootstrap/macos.sh)
exec zsh
```

> 首次运行如弹出 Xcode Command Line Tools 安装窗口，装完后重新执行同一条命令即可。

### Linux（Debian / Ubuntu / Fedora）

一键安装基础系统包、`chezmoi`、`mise`，切换默认 shell 为 `zsh` 并执行基础环境初始化（默认跳过 Java、Rust 和 AI CLI）：

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/urzeye/dotfiles/main/bootstrap/linux.sh)
exec zsh
```

### 离线 / 本地目录初始化

```bash
# 从本地 git 仓库初始化
chezmoi init --apply --guess-repo-url=false /path/to/dotfiles

# 从解压目录初始化
mkdir -p ~/.local/share/chezmoi
rsync -a /path/to/unzipped-dotfiles/ ~/.local/share/chezmoi/
chezmoi init --apply
```

> 注：离线初始化仅部署配置文件；运行 `mise run setup` 安装工具链仍需网络。

---

## 日常维护

### 同步远端更新

```bash
chezmoi update
mise run -o keep-order setup       # 同步基础环境与 dotfiles
mise run -o keep-order setup:full  # 同步完整环境（含 Java / Rust / AI CLI）
exec zsh
```

> 在已加载本仓库 zsh 配置的终端里，可用 `mr setup` / `mr setup:full` 替代 `mise run -o keep-order ...`。

### 升级工具版本

CLI 工具统一使用 `latest`，运行时按主/次版本（或 LTS）跟踪，随时可一键升级：

```bash
mise upgrade
brew upgrade urzeye/tap/lazyssh  # macOS 上 lazyssh 由 Homebrew tap 安装
```

### 修改并提交配置

```bash
chezmoi edit ~/.config/mise/config.toml
chezmoi diff
chezmoi apply

# 提交更改到 git 仓库
chezmoi cd
git status
git add -A && git commit -m "chore: update dotfiles" && git push
```

- 仅应用本地配置（不拉远端）：`chezmoi apply`
- 强制以仓库版本覆盖本机修改：`chezmoi apply --force`
- 添加新文件纳入管理：`chezmoi add ~/.some/file`

---

## Mise 任务

所有 setup 流程精简为 3 个扁平任务，不再拆分碎片子任务：

| 任务 | 说明 |
| --- | --- |
| `mise run setup` | 同步基础 CLI 工具、macOS Brewfile、应用 dotfiles、初始化 `~/.ssh/config.local`、绑定常见代码文件默认用 VS Code 打开、生成 Zsh 静态补全并校验 Ghostty 配置 |
| `mise run setup:ai` | 安装 / 更新 AI CLI 工具链（Codex、OpenSpec、Claude Code、Antigravity CLI `agy`） |
| `mise run setup:full` | `setup` + 将 Java / Maven / Rust / tokei 写入本机 `~/.config/mise/config.local.toml` 并安装 + `setup:ai` |

Linux 或轻量环境如需单独补装可选语言，写入本机 `config.local.toml`（不污染受管的 `config.toml`）即可：

```bash
mise use --path ~/.config/mise/config.local.toml java@oracle-graalvm-25 maven@latest
mise use --path ~/.config/mise/config.local.toml rust@latest tokei@latest
mise run setup:ai
```

### AI CLI 工具链（`setup:ai`）

| 工具 | 安装方式 | 命令 |
| --- | --- | --- |
| OpenAI Codex | `pnpm add -g @openai/codex` | `codex` |
| OpenSpec | `pnpm add -g @fission-ai/openspec@latest` | `openspec` |
| Claude Code | `curl -fsSL https://claude.ai/install.sh \| bash` | `claude` |
| Antigravity CLI | `curl -fsSL https://antigravity.google/cli/install.sh \| bash` | `agy` |

> 提示：首次安装 `agy` 时安装脚本可能会往 `~/.zshrc` 末尾追加一行 `PATH` 导出；本仓库的 `~/.zshrc` 已内置 `~/.local/bin`，事后运行一次 `chezmoi apply` 即可保持干净。若批量安装 mise 工具触发 GitHub API 匿名限流，可先 `gh auth login` 或导出 `GITHUB_TOKEN` 再重试。

---

## 常用工作流与速查

> 终端内随时运行 **`dh`** 查看完整速查手册：支持按模块查看（`dh vim`、`dh vscode`、`dh git`、`dh mise`、`dh ghostty`）或全文检索（`dh 分支`、`dh 书签`、`dh 剪贴板`）。

### Shell 别名与函数（`~/.config/zsh/common.zsh`）

| 命令 | 作用 |
| --- | --- |
| `dh [模块/关键词]` | 用 `glow` 渲染查阅或检索全套 dotfiles 速查手册（`~/.config/zsh/cheatsheet.md`） |
| `ls` / `ll` / `la` / `lt` | `eza`（带图标、Git 状态、树形视图） |
| `cat` / `rg` | `bat`（Catppuccin Mocha 主题） / `rg --smart-case`（保留原生 `grep`/`find`） |
| `lg` / `lssh` | `lazygit` / `lazyssh`（自动绑定 `~/.ssh/config.local`） |
| `m` / `mr` / `v` / `mw` | `mise` / 顺序输出 `mise run` / `mise ls --current` / `mise watch` |
| `fe [query]` / `fcd [query]` | `fd + fzf` 模糊打开文件 / 跳转目录 |
| `fco` / `fgh` / `fkill` | `fzf` 切换 Git 分支 / 浏览提交 diff / 终止进程 |
| `gbc [base]` | 清理已合并（含 GitHub squash-merge PR）的本地分支 |
| `wx <cmd>` / `wxe <exts> <cmd>` | `watchexec` 文件变更自动重跑命令 |
| `port [端口]` / `killport <端口>` | 查看或终止监听指定 TCP 端口的进程 |
| `mkcd` / `cpwd` / `extract` | 建目录并进入 / 复制当前路径 / 万能解压常见压缩包 |
| `proxy [端口]` / `unproxy` / `myip` | 终端临时开关代理 / 查看局域网与公网 IP |
| `fixapp` / `openwith` / `flushdns` / `cdf` | macOS 移除应用隔离 / 查看修改默认打开方式 / 刷新 DNS / 跳到 Finder 目录 |
| `Ctrl-R` | `atuin` 紧凑历史搜索（再按 `Ctrl-R` 切换目录 / 工作区 / 全局过滤） |
| `Ctrl-E` / `→`（`左 Option+F`） | 采纳整条 / 逐词行内灰字预测（`zsh-autosuggestions`） |
| `Tab` / `Ctrl-T` / `Alt-C` | Zsh 彩色方向键菜单补全 / `fzf` 模糊选文件 / `fzf` 模糊跳目录 |

### 本机私有覆盖（`*.local` 分层）

- **Zsh（Login）**：`~/.zprofile`（受管）负责路径去重、Homebrew 零 fork 环境与国内镜像；本机专属路径（如 JetBrains Toolbox CLI 脚本）写入 `~/.zprofile.local`（不入库，由 `~/.zprofile` 自动加载）。
- **Mise**：`~/.config/mise/config.toml`（受管）只维护通用基础工具；本机可选工具链（如 Java / Rust）或单机版本覆写写入 `~/.config/mise/config.local.toml`（`mise` 原生自动加载，不入库）。
- **SSH**：`~/.ssh/config`（受管）按顺序引入 `~/.orbstack/ssh/config`、`~/.ssh/config.d/*.conf`（跨机默认项）与 `~/.ssh/config.local`（不入库）。直接运行 `lssh` / `lazyssh` 即可管理个人主机，文件缺失时会自动初始化。
- **Git**：`~/.gitconfig`（受管）末尾自动引入 `~/.gitconfig.local`（不入库）。如需按机器覆写邮箱、签名密钥或 `gh` credential helper，直接写入 `~/.gitconfig.local`，不会污染受管配置。

生成默认 SSH 密钥：

```bash
mkdir -p ~/.ssh && chmod 700 ~/.ssh
ssh-keygen -t ed25519 -a 64 -f ~/.ssh/id_ed25519 -C "$(whoami)@$(hostname)-$(date +%F)"
```

### Ghostty 常用快捷键（macOS）

完整快捷键与场景指南见 [cheatsheet.md](private_dot_config/zsh/cheatsheet.md#5-ghostty-终端快捷键与用法macos)，终端内可直接执行 `dh ghostty` 或 `gkeys` 随时查阅。

| 快捷键 | 操作 |
| --- | --- |
| `Cmd+D` / `Cmd+Shift+D` | 向右 / 向下分屏 |
| `Cmd+Option+方向键` | 在分屏间切换焦点 |
| `Cmd+Enter` / `Cmd+Shift+E` | 缩放当前分屏 / 均分所有分屏 |
| `Cmd+Shift+左右方向键` | 切换标签页 |
| `Cmd+Shift+R` / `Cmd+Shift+O` | 重载配置 / 打开配置文件 |

---

## 受管文件与目录

| 目标路径 | 平台 | 说明 |
| --- | --- | --- |
| `~/.zprofile`、`~/.zshrc`、`~/.config/zsh/**` | 通用 | Login 环境、Homebrew 镜像、PATH 引导、`mise activate`、共享与平台分层 zsh 配置 |
| `~/.config/mise/config.toml` | 通用 | 运行时、CLI 工具、国内镜像源与 setup 任务 |
| `~/.config/atuin/config.toml` | 通用 | Atuin 紧凑模式历史搜索配置 |
| `~/.config/starship.toml` | 通用 | Starship 终端提示符配置 |
| `~/.gitconfig`、`~/.config/git/ignore` | 通用 | Git 默认配置、`delta`（Catppuccin Mocha）与全局忽略规则 |
| `~/.vimrc`、`~/.vim/colors/catppuccin_mocha.vim` | 通用 | 轻量跨终端 Vim 配置与单文件 Catppuccin Mocha 主题（旧终端自动回退原生主题） |
| `~/.ssh/config`、`~/.ssh/config.d/00-defaults.conf`、`~/.ssh/config.local.example` | 通用 | SSH 分层配置骨架 |
| `~/.Brewfile` | macOS | Homebrew CLI、桌面应用与字体声明 |
| `~/.config/ghostty/config`、`~/.local/bin/ghostty`、`~/.local/bin/openwith` | macOS | Ghostty 配置、CLI 启动器封装与默认打开方式管理脚本 |
| `~/.config/karabiner/karabiner.json` | macOS | Karabiner-Elements 外接键盘改键配置 |
| `~/Library/Application Support/lazygit/config.yml` | macOS | Lazygit 配置（由公共模板渲染） |
| `~/.config/lazygit/config.yml` | Linux | Lazygit 配置（由公共模板渲染） |

**刻意不受 `chezmoi` 管理的本机文件**：`~/.zprofile.local`、`~/.config/mise/config.local.toml`、`~/.ssh/config.local`、`~/.gitconfig.local`、`~/Library/Preferences/pnpm/rc`。
