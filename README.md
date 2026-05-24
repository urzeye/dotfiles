# dotfiles

个人 dotfiles，使用 `chezmoi` 管理文件，使用 `mise` 管理运行时、CLI 工具和 setup 任务。

## 全新安装

macOS:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/urzeye/dotfiles/main/bootstrap/macos.sh)
exec zsh
```

如果首次运行弹出 Command Line Tools 安装器，装完后再执行一次同一条命令。

Linux:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/urzeye/dotfiles/main/bootstrap/linux.sh)
exec zsh
```

Linux 支持 Debian / Ubuntu / Fedora。基础 setup 不安装 Java、Rust 和 AI CLI，需要时单独补：

```bash
mise run setup:java
mise run setup:rust
mise run setup:ai
```

## 同步更新

拉取远端并应用到本机：

```bash
chezmoi update
cd ~/.config/mise
mise run -o keep-order setup
exec $SHELL -l
```

macOS 如果要同步完整开发环境：

```bash
chezmoi update
cd ~/.config/mise
mise run -o keep-order setup:full
exec $SHELL -l
```

只应用本机 source state，不拉远端：

```bash
chezmoi apply
exec $SHELL -l
```

## 修改配置

常用编辑流程：

```bash
chezmoi edit ~/.config/mise/config.toml
chezmoi diff
chezmoi apply
chezmoi cd
git status
git add .
git commit -m "chore: update dotfiles"
git push
```

添加新文件：

```bash
chezmoi add ~/.some/file
chezmoi cd
git status
```

强制覆盖目标文件并应用当前仓库配置：

```bash
cd ~/.config/mise
mise run setup:config:force
```

## Setup 任务

入口任务：

```bash
mise run setup       # 基础环境、应用、GitHub CLI、chezmoi、SSH、shell 校验
mise run setup:full  # setup + Java + Rust + AI CLI
```

按需任务：

```bash
mise run setup:java
mise run setup:rust
mise run setup:ai
mise run setup:ssh
```

常用检查：

```bash
mise ls --current
chezmoi managed
lazyssh --version
```

macOS 可额外检查：

```bash
ghostty +validate-config
brew bundle check --file="$HOME/.Brewfile" --no-upgrade
```

## SSH

SSH 配置分工：

- `~/.ssh/config`：chezmoi 管理的入口文件
- `~/.ssh/config.d/00-defaults.conf`：跨机器默认项
- `~/.ssh/config.local`：本机私有主机配置，不进仓库，由你或 `lazyssh` 修改

初始化本机 SSH 工作流：

```bash
mise run setup:ssh
lazyssh
```

生成默认密钥：

```bash
mkdir -p ~/.ssh && chmod 700 ~/.ssh
ssh-keygen -t ed25519 -a 64 -f ~/.ssh/id_ed25519 -C "$(whoami)@$(hostname)-$(date +%F)"
```

## 离线安装

本地 git 仓库：

```bash
chezmoi init --apply --guess-repo-url=false /path/to/dotfiles
```

解压后的普通目录：

```bash
mkdir -p ~/.local/share/chezmoi
rsync -a /path/to/unzipped-dotfiles/ ~/.local/share/chezmoi/
chezmoi init
chezmoi apply
```

完整 setup 仍需要网络安装系统包、mise 工具和 pnpm/uv 工具。

## 受管文件

- `~/.gitconfig`
- `~/.vimrc`
- `~/.zshrc`
- `~/.ssh/config`
- `~/.ssh/config.d/00-defaults.conf`
- `~/.ssh/config.local.example`
- `~/.config/mise/config.toml`
- `~/.config/starship.toml`
- `~/.config/zsh/**`
- macOS: `~/.Brewfile`
- macOS: `~/.config/ghostty/config`
- macOS: `~/Library/Application Support/lazygit/config.yml`
- Linux: `~/.config/lazygit/config.yml`

本机持久文件，不受 `chezmoi` 管理：

- `~/.ssh/config.local`
- `~/Library/Preferences/pnpm/rc`

## 入口文件

- `~/.config/mise/config.toml`：工具版本、环境变量、setup 任务
- `~/.zshrc`：PATH 引导、`mise activate`、zsh 配置入口
- `~/.config/zsh/shell.zsh`：加载 common + platform 配置
- `~/.config/zsh/common.zsh`：共享 alias/function
