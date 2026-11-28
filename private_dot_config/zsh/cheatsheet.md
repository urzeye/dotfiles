# Dotfiles 速查手册

> 终端随时查看：`dh`（全文）、`dh <模块>`（如 `dh git`、`dh vim`、`dh mise`、`dh ghostty`）、`dh <关键词>`（如 `dh 分支`、`dh 剪贴板`）。

## 1. Zsh 补全与历史（Completion / History / Atuin / FZF）

| 按键 / 命令 | 作用 | 使用场景 |
| --- | --- | --- |
| `Tab` | 补全当前词（彩色方向键菜单、忽略大小写） | 写新命令、记不清子命令/选项/路径（已含 `gh`/`uv`/`just`/`rg`/`mise` 等 14 个 CLI 补全） |
| `Ctrl-E` / `→` | 采纳整条行内灰字预测 | 重复以前跑过的熟命令，看到灰字直接吃掉回车 |
| `左 Option + F` | 逐词采纳行内灰字 | 前半句和历史一致、只想改后面参数时 |
| `Ctrl-R` | Atuin 紧凑历史搜索 | 搜过往命令；**再按一次 `Ctrl-R`** 循环切换「全局 / 主机 / 会话 / 仓库 / 当前目录」 |
| `Ctrl-T` | FZF 模糊选文件（带 `bat` 预览） | 在当前命令里快速插入深层文件路径 |
| `Alt-C` | FZF 模糊跳转目录 | 快速 `cd` 进深层子目录 |
| `**<Tab>` | FZF 模糊补全（如 `vim **<Tab>`、`kill <Tab>`） | 模糊挑文件或进程 |
| `fh` | `history \| fzf` | 临时用 fzf 过一遍 Zsh 历史 |

## 2. 文件、搜索与监控（Files / Search / Watch）

| 命令 | 实际执行 / 作用 | 说明 |
| --- | --- | --- |
| `ls` / `ll` / `la` / `lt` | `eza`（图标 + Git 状态 + 目录优先 / 树形 2 层） | 现代 `ls` 替代 |
| `cat` | `bat`（Catppuccin Mocha 主题） | 语法高亮查看文件 |
| `rg` | `rg --smart-case` | 超快全文搜索（小写忽略大小写，含大写严格匹配；原生 `grep`/`find` 未覆写） |
| `fd` | 现代 `find` | 快速按名找文件/目录 |
| `dust` | 彩色目录空间占用树 | 现代 `du` 替代，快速定位磁盘大文件 |
| `fe [词]` | `fd + fzf` 选文件并用 `vim` 打开 | 模糊找并直接编辑 |
| `fcd [词]` | `fd + fzf` 选目录并 `cd` | 跨目录快速跳转 |
| `fkill [信号]` | `fzf` 多选进程并 `kill`（默认 `-9`） | 交互式杀进程 |
| `z <词>` / `..` / `...` | `zoxide` 智能跳目录 / 上一级 / 上两级 | 越用越准的目录跳转 |
| `jqp` | `jq -C -S` | 彩色 + 按键排序格式化 JSON |
| `wx <命令>` | `watchexec -r -- <命令>` | 文件变更自动重跑命令 |
| `wxe <后缀> <命令>` | `watchexec -r -e <后缀> -- <命令>` | 仅指定后缀文件变更时重跑（如 `wxe go,toml go test ./...`） |

## 3. Git & Lazygit

### 常用 Git 快捷命令

| 命令 | 作用 |
| --- | --- |
| `lg` | 启动 `lazygit` |
| `gst` / `gsw` / `gcm` | `git status` / `git switch` / `git commit -m` |
| `gp` / `gl` / `glg` | `git push` / `git pull` / 彩色分支图日志 |
| `fco` | `fzf` 模糊选择本地或远程分支并切换 |
| `fgh` | `fzf` 预览提交历史并查看选中 commit 完整 diff |
| `gbc [base]` | 清理已合并到 `main`（含 GitHub squash-merge PR）的本地分支 |

### Lazygit 自定义 GitHub 快捷键

| 快捷键 | 上下文 | 作用 |
| --- | --- | --- |
| `Ctrl-O` | 全局 / 文件 / 提交 / 提交内文件 | 在浏览器打开当前仓库 / 选中文件 / 选中 commit |
| `Ctrl-P` | 全局 | 打开当前分支 PR（无 PR 时直接去创建） |
| `Ctrl-T` | 全局 | 打开当前分支 PR 的 CI Checks 页面 |
| `Ctrl-A` | 全局 | 打开仓库 GitHub Actions 页面 |
| `Ctrl-L` / `Ctrl-N` | 全局 | 打开 Issues 列表 / 新建 Issue |
| `e` | 文件 | 编辑文件（macOS 用 VS Code，Linux 用 `vim`） |

## 4. Vim

> `<Leader>` 键为 **空格（`Space`）**，与 VSCodeVim 肌肉记忆对齐：默认隔离系统剪贴板（防 `dd` 冲掉剪贴板）、开启智能相对行号、模式感知光标、鼠标、无 `.swp`、持久 undo（`~/.vim/undo`）。

| 快捷键 | 模式 | 作用 |
| --- | --- | --- |
| `jk` / `jj` | Insert（`jk` 含 Visual） | 快速退回 Normal 模式（替代 `Esc`） |
| `H` / `L` | Normal / Visual / Operator | 跳到当前行首非空字符（`^`） / 行尾（`$`） |
| `空格 + 空格` | Normal | 一键清除搜索高亮（`:nohlsearch`） |
| `空格 + w` / `空格 + q` | Normal | 快速保存（`:w`） / 退出（`:q`） |
| `空格 + y` / `空格 + p` / `P` | Normal / Visual | 复制到系统剪贴板 / 从系统剪贴板粘贴 |
| `空格 + d` | Normal / Visual | 删除到黑洞寄存器（不污染剪贴板/寄存器） |
| `p` / `>` / `<` | Visual | 粘贴不覆写寄存器 / 缩进并保持选中 |
| `空格 + v` | Normal | 选中光标下整个单词（`viw`） |
| `空格 + a` / `空格 + '` | Normal | 标记位置并全选 / 跳回原标记位置 |
| `空格 + r` | Normal | 快速全局确认替换光标下单词（`%s///gc`） |
| `空格 + sv` / `空格 + sh` | Normal | 竖向分屏 / 横向分屏 |
| `空格 + h/j/k/l` | Normal | 调整当前分屏宽 / 高 |

## 5. Mise / Chezmoi / SSH / AI CLI

### Mise（运行时、CLI 与任务）

| 命令 | 作用 |
| --- | --- |
| `m` / `v` / `mw` | `mise` / `mise ls --current` / `mise watch` |
| `mr setup` | 同步基础工具、Brewfile、dotfiles、SSH 与 14 个 Zsh 静态补全 |
| `mr setup:ai` | 安装 / 更新 AI CLI（`codex`、`openspec`、`claude`、`agy`） |
| `mr setup:full` | `setup` + 安装 Java / Maven / Rust / tokei（写入本机 `config.local.toml`）+ `setup:ai` |
| `mise up` | 升级所有 `latest` 及主/次版本范围内的工具 |

### Chezmoi（配置管理）

| 命令 | 作用 |
| --- | --- |
| `chezmoi edit <目标文件>` | 编辑受管源文件（如 `chezmoi edit ~/.config/mise/config.toml`） |
| `chezmoi diff` / `chezmoi apply` | 预览差异 / 应用到本地 |
| `chezmoi update` | 拉取远端并应用 |
| `chezmoi cd` | 进入源仓库目录做 git 提交与推送 |

### SSH & AI CLI

| 命令 | 作用 |
| --- | --- |
| `lssh` / `lazyssh` | 管理 `~/.ssh/config.local` 个人主机（缺失时自动初始化） |
| `codex` / `claude` / `agy` / `openspec` | OpenAI Codex / Claude Code / Antigravity CLI / OpenSpec |

> **本机私有覆盖（不入仓库）**：`~/.config/mise/config.local.toml`、`~/.gitconfig.local`、`~/.ssh/config.local`、`~/.ssh/config.d/99-*.conf`。

## 6. Node & Java 构建别名（Dev / pnpm / Maven）

| 命令 | 实际执行 |
| --- | --- |
| `ni` / `ns` / `nd` / `nb` | `pnpm install` / `pnpm start` / `pnpm dev` / `pnpm build` |
| `mc` / `mi` / `mdt` | `mvn clean` / `mvn install` / `mvn dependency:tree` |
| `mcp` / `mist` | `mvn clean package -DskipTests` / `mvn install -DskipTests` |

## 7. Ghostty 核心 8 键（macOS）

> 完整 25 键详解与场景指南请运行 **`dh ghostty`** 或 **`gkeys`**。

1. `Cmd+D` / `Cmd+Shift+D`：向右 / 向下分屏
2. `Cmd+Option+方向键`：切换分屏焦点
3. `Cmd+Ctrl+方向键`：调整分屏大小（20px）
4. `Cmd+Enter` / `Cmd+Shift+Enter`：放大还原分屏 / 切换全屏
5. `Cmd+Shift+E`：均分所有分屏
6. `Cmd+T` / `Cmd+Shift+←→` / `Cmd+Shift+[]`：新标签 / 切标签 / 搬动标签
7. `Cmd+W` → `Cmd+Option+W` → `Cmd+Shift+W`：关当前分屏 → 关标签页 → 关窗口
8. `Cmd+Shift+O` / `Cmd+Shift+R`：打开配置 / 热重载配置
