# Neovim 快捷键与 AI 工作流

这份文档记录当前配置中的源码阅读、编辑、Rust、调试和 AI 快捷键，并解释每个入口适合解决什么问题。保留原文件名，方便沿用已有链接；AI 部分也可以作为 `VIDEO-03-AI工作流.md` 的配套讲义。

## 源码阅读：C++ / Python / Rust

下面的按键在普通模式使用。`<leader>` 是空格；大小写不同代表不同的键，例如 `<leader>cp` 是“空格、c、p”，`<leader>cP` 最后按 `Shift+p`。

| 快捷键 | 作用 | 使用说明 |
| --- | --- | --- |
| `<leader>cs` | 开关 Aerial 代码大纲 | 先看文件里的类、函数和整体结构 |
| `<leader>ut` | 开关顶部代码上下文 | 滚动时保留当前函数、类或条件块 |
| `<leader>cp` | Glance 定义预览 | 在当前阅读位置查看光标处符号的实现 |
| `<leader>cP` | Glance 引用预览 | 查看符号在哪里使用 |
| `gd` | 跳转定义 | 直接进入实现 |
| `gD` | 跳转声明 | C/C++ 中区分声明和定义时有用 |
| `gr` | 查找引用 | 使用 Snacks 列表和预览 |
| `gI` | 查找实现 | 追踪接口、trait 等的实现；取决于语言服务支持 |
| `gy` | 跳转类型定义 | 查看变量、参数所对应的类型 |
| `gai` | 查看调用者 | 谁调用当前函数；需要语言服务支持调用层级 |
| `gao` | 查看被调用函数 | 当前函数调用了谁；需要语言服务支持调用层级 |
| `<leader>ss` | 当前文件符号搜索 | 按名字查找函数或类 |
| `<leader>sS` | 工作区符号搜索 | 在项目中查找符号 |
| `K` | 预览折叠代码或查看悬浮文档 | 折叠处优先预览，否则使用 LSP hover |
| `Ctrl-o` / `Ctrl-i` | 跳转历史后退 / 前进 | 跟进调用链后回到原位置 |
| `]f` / `[f` | 下一个 / 上一个函数 | 使用 Treesitter 文本对象 |
| `zM` / `zR` | 折叠 / 展开全部代码 | 先看结构，再展开关注的部分 |
| `<leader>gH` | 当前文件 Git 历史 | 用 Diffview 理解代码如何演变 |

Glance 预览列表中：`j/k` 选择位置，`Tab` 切换下一个位置，`Enter` 跳转，`v` 在垂直分屏中打开，`q` 或 `Esc` 关闭列表并返回阅读处。按 `<leader>l` 在列表和代码预览之间切换；预览代码窗口中用 `Q` 关闭。

`gr` 会等待后续按键（当前 `timeoutlen` 为 500 毫秒），以便同时使用 Neovim 自带的 `grn` 重命名、`gri` 查实现、`gra` 代码操作、`grr` 查引用和 `grt` 查类型定义。

## 编辑：对齐与撤销历史

| 快捷键 | 模式 | 作用 |
| --- | --- | --- |
| `g=` | Normal / Visual | 开始文本对齐 |
| `gA` | Normal / Visual | 开始带预览的文本对齐 |
| `<leader>U` | Normal | 开关 Undotree 撤销树；最后一个键是 `Shift+u` |

对齐示例：

- 用 `V` 选中多行后按 `g==`，按等号对齐。
- 普通模式按 `g=ip=`，对齐当前段落中的等号。
- 选中多行后按 `gA`，再按 `=` 预览对齐结果，回车确认。

**对齐入口已从 `ga` 改为 `g=`。** 旧用法 `gaip` 会先匹配调用者查询 `gai`，因此不再使用。`gA` 的预览入口保留。

## Rust、运行与调试

Rust 使用 rustaceanvim、rust-analyzer、Clippy、rustfmt、Neotest 和 CodeLLDB。先从 Cargo 项目打开 `.rs` 文件，等待语言服务附加；打开 `Cargo.toml` 时会自动加载 crates.nvim 辅助管理依赖。

| 快捷键 | 作用 | 适用范围 |
| --- | --- | --- |
| `<leader>cR` | 选择 Rust 运行目标 | Rust 文件；C++ 文件仍是格式化、保存、单文件编译运行 |
| `<leader>dr` | 选择 Rust 调试目标 | Rust 文件 |
| `<leader>ca` | 代码操作、快速修复 | Rust 使用专用代码操作，其余语言取决于 LSP |
| `<leader>cf` | 格式化 | Normal / Visual；Rust 通过语言服务使用 rustfmt |
| `<leader>tt` | 运行当前文件测试 | Rust / Python 已接入 Neotest |
| `<leader>tr` | 运行光标附近的测试 | Rust / Python |
| `<leader>ts` | 开关测试结果面板 | Neotest |
| `<F5>` | 开始 / 继续调试 | DAP |
| `<F1>` / `<F2>` / `<F3>` | 步入 / 步过 / 步出 | DAP |
| `<F7>` | 开关调试 UI | DAP |
| `<leader>db` | 切换断点 | DAP |
| `<leader>dB` | 设置条件断点 | DAP |

首次准备 Rust 工具链时执行：`rustup component add rust-analyzer rust-src rustfmt clippy`。CodeLLDB 由 Mason 管理；C++ 调试前需先生成带调试信息的可执行文件。

## 先选工作方式

- 需要跨文件理解、连续协作和明确审核 diff：使用 Claude Code。
- 需要在右侧终端持续对话、发送当前文件或选区，并在写入前审核修改：使用 Codex。
- 只需要行内补全：使用 `lazyvim.json` 中启用的 Copilot 或 Supermaven。
- 需要清空 Copilot Chat 上下文：使用 `<leader>aX`。

这里的重点不是同时调用多少模型，而是让不同交互方式各自承担清晰的职责。

## 使用前提

- `<leader>` 是空格键。
- Claude Code：本机已安装 `claude` CLI，并完成认证。
- Codex：本机已安装 Codex CLI，并完成 `codex login`。
- Antigravity：本机已安装 `agy` CLI，并完成登录及项目目录信任。
- AI 功能统一放在 `<leader>a*`；Codex 使用 `<leader>ao*`，Antigravity 使用 `<leader>ag*`。
- `<leader>g*` 留给 Git，`<leader>x*` 留给诊断与 Trouble。

录制或排错前可以先检查：

```bash
command -v claude
command -v codex
claude doctor
codex --version
```

不要在截图、录屏或公开日志中展示 token、API Key 和认证回调地址。

## Claude Code：项目级协作

Claude Code 适合需要较长上下文、跨文件修改和 diff 审核的任务。

| 快捷键 | 模式 | 作用 | 典型场景 |
| --- | --- | --- | --- |
| `<leader>ac` | Normal | 打开或关闭 Claude | 开始或收起会话 |
| `<leader>af` | Normal | 聚焦 Claude | 面板已打开，快速切回对话 |
| `<leader>ar` | Normal | 恢复上一段会话 | 继续上次未完成的任务 |
| `<leader>aC` | Normal | 继续当前会话 | 延续当前项目上下文 |
| `<leader>am` | Normal | 选择模型 | 根据任务复杂度切换模型 |
| `<leader>ab` | Normal | 添加当前 buffer | 明确把当前文件加入上下文 |
| `<leader>as` | Visual | 发送选区 | 只讨论一段代码 |
| `<leader>as` | 文件树 | 添加文件 | 从 Neo-tree 等文件树追加上下文 |
| `<leader>ay` | Normal | 接受 diff | 审核通过后落地修改 |
| `<leader>ad` | Normal | 拒绝 diff | 放弃不合适的修改 |

### 推荐流程

1. 用 `<leader>ac` 打开 Claude。
2. 用 `<leader>ab` 添加当前文件；需要更精确时，用 Visual 模式选中后按 `<leader>as`。
3. 让 Claude先解释计划，再生成修改。
4. 查看 diff，使用 `<leader>ay` 或 `<leader>ad` 做最终决定。
5. 运行测试并用 Git diff 再检查一次。

## Codex：终端式连续会话

当前配置使用 `pittcat/codex.nvim`。它通过 Snacks 打开右侧终端，并把文件路径、范围引用或实际代码发送到同一个 Codex 会话。

同时加载 `Cannon07/code-preview.nvim`，为 Codex 的 `apply_patch` 修改显示左右 diff。Neovim 启动的 Codex 使用本机 `~/.codex/nvim-review.config.toml` 审阅配置：只读沙箱、人工审批。普通终端中的 Codex 默认设置不受影响。迁移配置到另一台机器时，也需要复制这个 profile，并在 Codex 的 `/hooks` 中核对和信任其中的两个预览 hook。

| 快捷键 | 模式 | 作用 | 典型场景 |
| --- | --- | --- | --- |
| `<leader>aoc` | Normal / Terminal | 打开或关闭 Codex | 快速呼出或隐藏终端分栏 |
| `<leader>aof` | Normal / Terminal | 打开并聚焦 Codex | 直接进入会话继续输入 |
| `<leader>aob` | Normal | 发送当前文件路径 | 让 Codex读取当前文件 |
| `<leader>aos` | Visual | 发送选区 | 按当前默认的引用模式发送 |
| `<leader>aor` | Visual | 发送范围引用 | 显式发送 `@file#Lx-Ly` |
| `<leader>aoC` | Visual | 发送代码内容 | 直接把选中的文本送入会话 |
| `<leader>aoq` | Normal | 关闭 diff 预览 | 拒绝修改后清理预览；关闭本身不代表接受或拒绝 |

### 先审阅，再写入

1. 重启 Neovim，并用 `<leader>aoc` 启动一个新的 Codex 会话；已运行的旧会话不会自动切换审批设置。
2. Codex 提出补丁后，Neovim 在新标签页显示 `CURRENT`（原内容）与 `PROPOSED`（建议内容）。两个预览缓冲区均为只读，不要用 `:w` 接受修改。
3. 审阅后用 `<leader>aof` 返回 Codex 终端，在审批提示中选择 `Yes, proceed` 接受本次补丁，或按 `Esc` 拒绝。不要选择“不再询问这些文件”，否则后续修改可能跳过确认。
4. 接受后 Codex 写入文件，预览自动关闭。拒绝后文件保持原样；用 `<leader>aoq` 关闭残留预览。

审批按一次补丁进行，不支持在此界面逐个 hunk 接受。Shell 命令或其他工具直接写文件不一定有这种 diff 预览；只读沙箱仍会限制写入，遇到命令审批时需审阅命令本身。若主动切换权限模式或批准额外写入权限，后续行为会随之变化。

### 引用还是粘贴内容

- 项目文件已保存在磁盘上：优先发送路径或范围引用，信息更短，也便于 Codex 自己读取周边代码。
- 内容尚未保存或来自临时 buffer：发送实际代码内容。
- 只想继续聊天：先用 `<leader>aof` 聚焦，不必重复发送上下文。

## Antigravity：agy 终端会话

当前配置从仓库内的 `local/agy.nvim` 加载插件，使用 Snacks 右侧终端。每个 Git 项目保留独立会话。

| 快捷键 | 模式 | 作用 |
| --- | --- | --- |
| `<leader>agc` | Normal / Terminal | 显示或隐藏 agy 终端，隐藏后进程继续运行 |
| `<leader>agf` | Normal / Terminal | 打开并聚焦 agy |
| `<leader>agC` | Normal | 继续最近会话；已有运行中的项目会话时聚焦现有会话 |
| `<leader>agb` | Normal | 填入当前文件路径 |
| `<leader>agB` | Normal | 填入整个缓冲区内容，包括未保存修改 |
| `<leader>ags` | Visual | 填入所选行内容、路径和行号 |
| `<leader>agr` | Visual | 仅填入所选行的路径及行号引用 |

发送操作只填入输入框，**不会自动提交**。第一次发送若还没启动 agy，只打开终端；完成登录或信任提示后，回到文件重新发送。路径和行号引用要求文件已保存，选区内容以完整行为单位发送。

## Copilot Chat 与行内补全

`lazyvim.json` 启用了 Copilot、Copilot Chat 和 Supermaven。它们属于“输入时辅助”这一层，不替代 Claude 或 Codex 的项目级任务。

当前额外配置的快捷键只有：

| 快捷键 | 模式 | 作用 |
| --- | --- | --- |
| `<leader>aX` | Normal / Visual | 清空 Copilot Chat 会话 |

其余键位由 LazyVim extras 提供，教学时应通过 `which-key` 或插件帮助页现场确认，不要在文档中复制一份容易过期的默认键位表。

## 三个可复用的教学案例

### 解释代码

选中一个函数，用 Claude `<leader>as` 或 Codex `<leader>aos` 发送，并要求先解释输入、输出和边界条件，不立即修改。

### 修复诊断

先展示 LSP 诊断，再把相关文件或选区发送给 AI。强调“诊断由工具产生，AI 帮助解释和提出修复”，不要把两者混为一谈。

### 审核修改

让 AI 完成一个很小的改动，然后依次检查 diff、运行测试、决定接受或继续修改。教学重点应放在审核闭环，而不是回答速度。

## 维护检查

快捷键变化后，按功能核对对应配置与本文档：

1. `lua/plugins/claudecode.lua`
2. `lua/plugins/codex.lua`
3. `lua/plugins/agy.lua` 与 `local/agy.nvim`
4. `lua/plugins/glance.lua`、`lua/plugins/editing.lua`、`lua/plugins/keymap-alignment.lua`
5. `lua/plugins/rust.lua`、`lua/plugins/dap.lua`、`lua/config/keymaps.lua`
6. 本文档、README 与对应的 `VIDEO-*.md` 教学文档

可以用下面的命令发现过时引用：

```bash
rg -n -i 'claude|codex|copilot' README.md *.md lua lazyvim.json
```
