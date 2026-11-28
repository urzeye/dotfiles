# Dotfiles 详版速查手册

> 终端随时查看：**`dh`**（全文分页）、**`dh <模块>`**（如 `dh zsh`、`dh files`、`dh git`、`dh vim`、`dh ghostty`、`dh mise`、`dh dev`）、**`dh <关键词>`**（如 `dh 分屏`、`dh 分支`、`dh 剪贴板`）。

---

## 1. Zsh 补全、历史与导航（Zsh / Completion / History / Atuin / FZF）

### 核心按键分工

| 按键 / 命令 | 负责工具 | 作用与使用场景 |
| --- | --- | --- |
| `Tab` | Zsh `compinit` | 补全当前词（彩色方向键菜单、忽略大小写）；适合敲**新命令**或查子命令/参数/路径 |
| `Ctrl-E` / `→` | `zsh-autosuggestions` | 采纳**整条**行内灰字预测；适合跑以前敲过的熟命令，看到灰字对了直接回车 |
| `左 Option + F` | `zsh-autosuggestions` | **逐词**采纳行内灰字；适合前半句一样、只想改后面参数时 |
| `Ctrl-R` | `atuin` | 紧凑历史搜索（20 行内联弹窗，跨分屏共享全量历史） |
| `↑` / `↓` | `atuin` | 历史上下翻查 |
| `Ctrl-T` | `fzf` | 模糊挑选文件（带 `bat` 高亮预览）并插入当前命令行 |
| `Alt-C` | `fzf` | 模糊选择深层子目录并直接 `cd` 进去 |
| `**<Tab>` | `fzf` | 触发 FZF 模糊补全（如 `vim **<Tab>`、`kill <Tab>`、`ssh **<Tab>`） |
| `fh` | `history \| fzf` | 临时用 `fzf` 检索当前 `~/.zsh_history`（已扩容至 50,000 条 + `SHARE_HISTORY`） |

> **记忆口诀**：**`Tab` 探新命令，`Ctrl-E` / `→` 吃灰字，`Ctrl-R` 翻历史。**

### Atuin 与静态补全技巧
- **切过滤范围**：按 `Ctrl-R` 打开 Atuin 后，**再次按 `Ctrl-R`** 可循环切换范围（`全局 → 主机 → 当前会话 → 当前 Git 仓库 → 当前目录`）。
- **执行 vs 编辑**：在 Atuin 里选中命令后，按 **`Enter`** 立即执行，按 **`Tab`** 只上屏编辑不立即执行。
- **已内置静态补全（15 个 CLI）**：`atuin`、`bat`、`chezmoi`、`codex`、`delta`、`fd`、`gh`、`glow`、`just`、`mise`、`pnpm`、`rg`、`starship`、`uv`、`yq`（加上系统/Brew/OrbStack 自带的 `git`、`brew`、`ghostty`、`op`、`orb`）。
- **刷新补全**：安装或升级工具后跑一次 `mr setup` 即会自动更新 `~/.local/share/zsh/completions/` 并清理 `zcompdump` 缓存。

---

## 2. 文件、搜索、磁盘与运维 CLI（Files / Search / Disk / Watch / CLI）

### 日常浏览与搜索

| 命令 | 底层工具 | 作用与示例 |
| --- | --- | --- |
| `ls` / `ll` / `la` / `lt` | `eza` | 图标 + Git 状态 + 目录优先 / 详细列表 / 含隐藏文件 / 2 层目录树 |
| `cat` | `bat` | 带行号与 `Catppuccin Mocha` 语法高亮查看文件（纯文本可用 `bat -p`） |
| `rg <词>` | `ripgrep` | 超快全文搜索（已设 `--smart-case`：全小写忽略大小写，含大写严格匹配；原生 `grep` 未覆写） |
| `fd <词>` | `fd` | 快速按文件名搜索（原生 `find` 未覆写） |
| `dust [目录]` | `dust` | 彩色目录空间占用树，快速定位磁盘大文件 |
| `z <词>` / `..` / `...` | `zoxide` | 智能目录跳转（如 `z chezmoi`）/ 上一级 / 上两级 |
| `du` / `df` | 系统自带 | 自动带 `-h` 人类可读单位 |

### FZF 交互式效率函数

| 命令 | 作用 |
| --- | --- |
| `fe [初始词]` | `fd + fzf` 模糊选文件（带 `bat` 预览）并直接用 `vim` 打开 |
| `fcd [初始词]` | `fd + fzf` 模糊选目录并 `cd` 跳转 |
| `fkill [信号]` | `fzf` 多选进程并 `kill`（默认信号 `9`，可用 `Tab` 多选） |

### 常用开发与运维 CLI

| 命令 | 作用与典型示例 |
| --- | --- |
| `glow [文件]` | 终端排版渲染 Markdown（如 `glow -p README.md`） |
| `jqp` / `jq` | `jqp` = `jq -C -S`（彩色 + 按 key 排序格式化 JSON） |
| `yq` | YAML / TOML / JSON 查询与修改（类似 `jq`） |
| `http` / `https` | HTTPie 友好接口调试（如 `https get api.github.com/zen`） |
| `btm` | `bottom` 现代终端系统监控（CPU / 内存 / 磁盘 / 进程） |
| `gping <主机>` | 带实时折线图的 ping（如 `gping 1.1.1.1 223.5.5.5`） |
| `tldr <命令>` | `tlrc` 命令速查示例（如 `tldr tar`、`tldr ffmpeg`） |
| `wx <命令>` | `watchexec -r -- <命令>`：文件一改自动重跑 |
| `wxe <后缀> <命令>` | 仅指定后缀改动时重跑（如 `wxe go,toml go test ./...`） |
| `tokei` | 代码行数与语言统计（`setup:full` 可选安装） |
| `just` | 项目 `justfile` 任务执行器 |
| `mtr <主机>` | 路由追踪 + 丢包延迟诊断（Homebrew） |
| `ffmpeg` | 音视频转码与剪辑（Homebrew） |

---

## 3. Git & Lazygit

### 终端 Git 快捷命令

| 命令 | 作用 |
| --- | --- |
| `lg` | 启动 `lazygit` |
| `gst` / `gd` / `gds` | `git status` / `git diff` / `git diff --staged` |
| `gsw` / `gswc <分支>` | `git switch`（`gsw -` 回上个分支） / 新建并切换分支（`git switch -c`） |
| `gsm` | 自动识别 `main`/`master` 并执行 `git switch <主干> && git pull` |
| `gswt <分支>` | 自动 `fetch` 并跟踪远程分支（支持 `gswt feat/foo` 或 `gswt origin/feat/foo`） |
| `gsync [主干]` | `git fetch --prune origin && git rebase origin/<主干>`（当前分支同步主干） |
| `gcm` / `gcan` / `gundo` | `git commit -m` / 追加进上次提交（`--amend --no-edit`） / 软撤回上次提交（`reset --soft HEAD~1`） |
| `gp` / `gpf` / `gl` | `git push` / 安全强推（`--force-with-lease`） / `git pull` |
| `glg` | 彩色图形化提交历史日志 |
| `fco` | `fzf` 模糊选择本地或远程分支并切换 |
| `fgh` | `fzf` 实时预览提交 diff，回车查看完整 commit |
| `gbc [base]` | 一键清理已合并到主干（含 GitHub squash-merge PR）的本地分支 |

### 已启用的 Git 现代化默认配置
- **高质量 Diff**：`delta` 并排高亮（`Catppuccin Mocha`）、`diff.algorithm = histogram`、`diff.colorMoved = default`。
- **冲突与变基**：`merge.conflictStyle = zdiff3`、`rerere.enabled = true`（记住冲突解法）、`rebase.autoStash = true`、`fetch.prune = true`。
- **智能排序与全局忽略**：`branch.sort = -committerdate`（最近活跃排最前）、`tag.sort = -version:refname`、全局 `~/.config/git/ignore`（自动忽略 `.DS_Store`、`*.swp`、`.mise.local.toml`）。
- **清理仓库大文件/历史**：已安装 `git-filter-repo`。

### Lazygit 自定义 GitHub 快捷键

| 快捷键 | 上下文 | 作用 |
| --- | --- | --- |
| `Ctrl-O` | 全局 / 文件 / 提交 / 提交文件 | 用浏览器在 GitHub 打开当前仓库 / 选中文件 / 选中 commit |
| `Ctrl-P` | 全局 | 打开当前分支 PR（若尚无 PR 则直接跳转创建页） |
| `Ctrl-T` | 全局 | 在浏览器打开当前分支 PR 的 CI Checks 页面 |
| `Ctrl-A` | 全局 | 打开仓库 GitHub Actions 页面 |
| `Ctrl-L` / `Ctrl-N` | 全局 | 打开 Issues 列表 / 创建新 Issue |
| `e` | 文件 | 编辑文件（macOS 调用 `code --goto`，Linux 调用 `vim`） |

> Lazygit 常用原生键：`Space` 暂存/取消、`a` 全部暂存、`c` 提交、`P`/`p` 推拉、`s` squash、`?` 查看全部键位。

---

## 4. Vim

> `<Leader>` 键为 **空格（`Space`）**，已与 VSCodeVim 肌肉记忆全面对齐：  
> 默认隔离系统剪贴板（防 `dd`/`x` 冲掉外部剪贴板）、智能相对行号（Normal 相对 / Insert 绝对）、模式感知光标（Insert 竖线 / Normal 方块）、鼠标支持、无 `.swp`、持久 undo（`~/.vim/undo`）、透明背景 16 色高亮。

| 快捷键 | 模式 | 作用 |
| --- | --- | --- |
| `jk` / `jj` | Insert（`jk` 含 Visual） | 快速退回 Normal 模式（替代 `Esc`） |
| `H` / `L` | Normal / Visual / Operator | 跳到当前行首非空字符（`^`） / 行尾（`$`） |
| `空格 + 空格` | Normal | 一键清除搜索高亮（`:nohlsearch`） |
| `空格 + w` / `空格 + q` | Normal | 快速保存（`:w`） / 退出（`:q`） |
| `空格 + y` | Normal / Visual | 复制到系统剪贴板 |
| `空格 + p` / `空格 + P` | Normal | 从系统剪贴板粘贴（光标后 / 光标前） |
| `空格 + p` | Visual | 用系统剪贴板替换选中文本（不污染任何寄存器） |
| `空格 + d` | Normal / Visual | 删除到黑洞寄存器（`"_d`，绝不覆盖剪贴板与寄存器） |
| `p` | Visual | 粘贴后不将旧选中文本覆盖进寄存器（`pgvy`） |
| `>` / `<` | Visual | 缩进 / 反缩进并保持选中状态 |
| `空格 + v` | Normal | 选中光标下整个单词（`viw`） |
| `空格 + a` / `空格 + '` | Normal | 标记位置并全选（`maggVG`） / 跳回原标记位置（`` `a ``） |
| `空格 + r` | Normal | 快速全局确认替换光标下单词（`g*:%s///gc`） |
| `空格 + sv` / `空格 + sh` | Normal | 向右竖分屏（`:vsplit`） / 向下横分屏（`:split`） |
| `空格 + h/j/k/l` | Normal | 微调当前分屏宽度 / 高度 |

> **记忆口诀**：`jk`/`jj` 退出、`H`/`L` 首尾、**双空格清高亮**、**`空格+y/p/d` 显式管剪贴板与黑洞删除**。

---

## 5. Ghostty 终端快捷键与用法（macOS）

> 键位说明：`super = Command`，`alt = Option`，`ctrl = Control`。  
> 配置文件：`~/.config/ghostty/config` 仅显式声明覆盖项，标注为「默认」的由 Ghostty 原生提供。  
> 已启用特性：Catppuccin Mocha 主题、微透明模糊、20MB scrollback、命令超 30 秒后台完成系统通知、`左 Option` 作 Alt、`shell-integration-features = true`（SSH 自动推送 terminfo 或降级兼容）。

### 5.1 窗口 / 标签页

| 快捷键 | 作用 | 来源 | 用法说明 |
| --- | --- | --- | --- |
| `Cmd+N` | 新窗口 | 默认 | 开一个完全独立的新 Ghostty 窗口 |
| `Cmd+T` | 新标签页 | 默认 | 日常多项目最常用，新标签继承当前工作目录 |
| `Cmd+Shift+←` | 上一个标签页 | 自定义 | 在标签页之间向左切换 |
| `Cmd+Shift+→` | 下一个标签页 | 自定义 | 在标签页之间向右切换 |
| `Cmd+Shift+[` | 当前标签页左移一位 | 自定义 | 调整标签页顺序，不是切换 |
| `Cmd+Shift+]` | 当前标签页右移一位 | 自定义 | 调整标签页顺序，不是切换 |
| `Cmd+Shift+Enter` | 切换当前窗口全屏 | 自定义 | 专注写代码/看日志时用（与原生 `Cmd+Enter` 互换） |
| `Cmd+Shift+W` | 关闭当前窗口 | 默认 | 会关掉该窗口里所有标签页和分屏，慎用 |

> **记忆**：**箭头切换标签，方括号搬动标签。**

### 5.2 分屏创建 / 关闭

| 快捷键 | 作用 | 来源 | 用法说明 |
| --- | --- | --- | --- |
| `Cmd+D` | 向右新建分屏 | 默认 | 左右对照代码、日志最常用 |
| `Cmd+Shift+D` | 向下新建分屏 | 默认 | 上下对照命令输出 |
| `Cmd+W` | 关闭当前 surface | 默认 | 有分屏时关当前分屏；没分屏时关当前标签/窗口里的焦点终端 |
| `Cmd+Option+W` | 关闭当前标签页 | 默认 | 会关掉该标签页里的所有分屏 |
| `Cmd+Shift+W` | 关闭当前窗口 | 默认 | 关闭窗口及其中所有标签页/分屏 |

> **关闭层级**：**`Cmd+W` 关当前分屏 → `Cmd+Option+W` 关整个标签页 → `Cmd+Shift+W` 关整个窗口。**

### 5.3 分屏导航与布局

| 快捷键 | 作用 | 来源 | 用法说明 |
| --- | --- | --- | --- |
| `Cmd+Option+←` | 焦点切到左侧分屏 | 默认 | 在多个分屏间移动光标焦点 |
| `Cmd+Option+→` | 焦点切到右侧分屏 | 默认 | 同上 |
| `Cmd+Option+↑` | 焦点切到上方分屏 | 默认 | 同上 |
| `Cmd+Option+↓` | 焦点切到下方分屏 | 默认 | 同上 |
| `Cmd+Enter` | 放大/还原当前分屏 | 自定义 | 临时把当前分屏最大化，再按一次还原 |
| `Cmd+Shift+E` | 均分当前窗口内所有分屏 | 自定义 | 分屏大小乱了时一键恢复均匀 |
| `Cmd+Ctrl+←` | 当前分屏向左调整 20 像素 | 自定义 | 微调分屏宽度（默认步长为 10px） |
| `Cmd+Ctrl+→` | 当前分屏向右调整 20 像素 | 自定义 | 微调分屏宽度 |
| `Cmd+Ctrl+↑` | 当前分屏向上调整 20 像素 | 自定义 | 微调分屏高度 |
| `Cmd+Ctrl+↓` | 当前分屏向下调整 20 像素 | 自定义 | 微调分屏高度 |

> **记忆**：**`Cmd+Option+方向` = 切分屏焦点；`Cmd+Ctrl+方向` = 调分屏大小；`Cmd+Enter` = 临时放大。**

### 5.4 配置与调试

| 快捷键 | 作用 | 来源 | 用法说明 |
| --- | --- | --- | --- |
| `Cmd+Shift+O` | 打开 Ghostty 配置 | 自定义 | 用系统默认编辑器打开配置（原生 `Cmd+,` 也可用） |
| `Cmd+Shift+R` | 重新加载 Ghostty 配置 | 自定义 | 改完配置立即生效，不用重启（原生 `Cmd+Shift+,` 也可用） |
| `Cmd+Shift+S` | 导出并打开完整 scrollback | 自定义 | 将完整历史输出写入临时文件并打开，方便查长日志 |

### 5.5 最推荐先记住的 8 个

1. `Cmd+D`：向右分屏
2. `Cmd+Shift+D`：向下分屏
3. `Cmd+Option+方向键`：切换分屏焦点
4. `Cmd+Ctrl+方向键`：调整分屏大小
5. `Cmd+Enter`：放大/还原当前分屏
6. `Cmd+Shift+E`：均分所有分屏
7. `Cmd+W` / `Cmd+Option+W` / `Cmd+Shift+W`：三级关闭
8. `Cmd+Shift+R`：改完配置后重载

### 5.6 典型使用场景

- **多项目并行**：`Cmd+T` 开新标签，`Cmd+Shift+←/→` 切换标签，`Cmd+Shift+[/]` 调整顺序。
- **左右看代码和日志**：`Cmd+D` 右分屏，`Cmd+Option+←/→` 切焦点。
- **上下跑命令和看输出**：`Cmd+Shift+D` 下分屏。
- **临时专注一个分屏**：`Cmd+Enter` 放大，再按还原。
- **分屏大小乱了**：`Cmd+Shift+E` 一键均分。
- **关闭分屏**：`Cmd+W` 只关当前分屏；整个标签页用 `Cmd+Option+W`。
- **调 Ghostty 配置**：`Cmd+Shift+O` 打开配置，改完 `Cmd+Shift+R` 热重载。

> 注意：`Cmd+Shift+[` / `Cmd+Shift+]` 在本配置里是**移动标签页位置**，切换标签页用 `Cmd+Shift+←/→`。如遇快捷键与其他应用冲突，可在 `~/.config/ghostty/config` 中调整对应 `keybind`。

---

## 6. Mise / Chezmoi / SSH / AI CLI

### Mise（运行时、CLI 与 Setup 任务）

| 命令 | 作用 |
| --- | --- |
| `m` / `v` / `mw` | `mise` / `mise ls --current` / `mise watch` |
| `mr setup` | 同步基础工具、Brewfile、dotfiles、SSH 与 15 个 Zsh 静态补全 |
| `mr setup:ai` | 安装 / 更新 AI CLI（`codex`、`openspec`、`claude`、`agy`） |
| `mr setup:full` | `setup` + 将 Java / Maven / Rust / tokei 写入本机 `config.local.toml` 并安装 + `setup:ai` |
| `mise up` | 一键升级所有 `latest` 及主/次版本范围内的工具 |
| `mise use --path ~/.config/mise/config.local.toml <tool>` | 在单机按需添加工具，不污染受管的 `config.toml` |

### Chezmoi（配置文件维护流程）

```bash
chezmoi edit ~/.config/mise/config.toml   # 编辑受管配置
chezmoi diff                              # 预览变更
chezmoi apply                             # 应用到本机
chezmoi cd && git status                  # 进入源仓库提交与推送
chezmoi update                            # 从远端拉取并应用
```

### 本机私有覆盖分层（`*.local`，均不入仓库）

| 文件路径 | 用途 |
| --- | --- |
| `~/.config/mise/config.local.toml` | 本机可选语言工具链（如 Java / Rust）或单机版本覆写 |
| `~/.gitconfig.local` | 本机私有 Git 邮箱、签名密钥、`gh` credential helper |
| `~/.ssh/config.local` | 本机个人 SSH 主机列表（由你或 `lssh` 直接管理） |
| `~/.ssh/config.d/99-*.conf` | 本机专属 SSH 扩展（如 macOS 上的 `99-1password.conf`） |

### SSH & AI CLI

| 命令 | 作用 |
| --- | --- |
| `lssh` / `lazyssh` | 交互式管理 `~/.ssh/config.local` 主机列表（文件缺失时自动初始化） |
| `codex` / `claude` / `agy` / `openspec` | OpenAI Codex / Claude Code / Antigravity CLI / OpenSpec |

---

## 7. Node / Java 构建与 macOS 工具生态（Dev / macOS）

### Node & Maven 快捷别名

| 命令 | 实际执行 |
| --- | --- |
| `ni` / `ns` / `nd` / `nb` | `pnpm install` / `pnpm start` / `pnpm dev` / `pnpm build` |
| `mc` / `mi` / `mdt` | `mvn clean` / `mvn install` / `mvn dependency:tree` |
| `mcp` / `mist` | `mvn clean package -DskipTests` / `mvn install -DskipTests` |

### macOS 配套效率工具（`dot_Brewfile`）

| 工具 | 用途 |
| --- | --- |
| OrbStack（`orb` / `docker`） | 轻量 Docker 与 Linux 虚拟机（已自动接入 Zsh PATH、补全与 `~/.ssh/config`） |
| 1Password（`op`） | 密码管理、SSH Agent 与命令行密钥注入（`op run --env-file=.env -- <cmd>`） |
| Karabiner-Elements | 外接键盘改键（`~/.config/karabiner/karabiner.json` 已由 `chezmoi` 托管） |
| Loop / AltTab / Ice | 窗口布局管理 / Windows 风格切窗 / 菜单栏图标收纳 |
| Mos / BetterDisplay / Amphetamine | 鼠标平滑滚动 / 外接屏 HiDPI 与亮度 / 防休眠 |
| Beyond Compare / Reqable | 文件与目录三方对比 / HTTP 抓包与接口调试 |
| Mole（`mole`） | macOS 空间与缓存清理工具 |
