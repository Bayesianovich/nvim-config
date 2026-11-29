# agy.nvim

在 Neovim 中使用 Antigravity CLI（`agy`）。复用 Snacks 右侧终端，每个 Git 项目保留一个会话；非 Git 文件使用 Neovim 当前工作目录。

需要 Neovim 0.11+、`folke/snacks.nvim`，以及 PATH 中的 `agy`。

## 本机安装

已经通过 `lua/plugins/agy.lua` 接入 LazyVim。源码随配置仓库保存在 `local/agy.nvim`，加载路径由 `vim.fn.stdpath("config")` 自动确定。

重启 Neovim，按 `<leader>agc` 打开。首次运行按照 agy 自身提示完成登录和目录信任。`<leader>` 在默认 LazyVim 中为空格。

- `<leader>agc`：显示/隐藏终端，隐藏后任务继续运行。
- `<leader>agf`：打开并聚焦终端。
- `<leader>agC`：没有运行中会话时，以 `agy --continue` 继续最近会话；否则聚焦现有会话。
- `<leader>agb`：填入当前文件绝对路径。
- 可视模式 `<leader>ags`：填入所选行的内容、路径及行号。
- 可视模式 `<leader>agr`：仅填入路径及行号引用。
- `<leader>agB`：填入整个缓冲区内容，包括未保存修改。

发送选区以完整行为单位，包括字符选区和块选区涉及的行。路径通过 JSON 字符串表示，代码围栏会避开内容中已有的反引号。

发送操作只粘贴到 agy 输入框，不自动提交；请在 agy 已进入普通提示词输入状态后使用。补充你的要求，再按回车。首次发送若尚未启动 agy，只打开终端，完成提示后需回到文件重新发送。路径和行号引用要求文件已保存；发送文本不会替你保存文件。

终端关闭后可重新打开；返回文件时检查磁盘变更，不强制覆盖有未保存修改的缓冲区。登录、模型选择、权限确认、会话管理使用 agy 自身界面。本插件不提供 Claude Code 专用的 diff 接受/拒绝协议。

## 独立配置

```lua
{
  dir = "/absolute/path/to/agy.nvim",
  dependencies = { "folke/snacks.nvim" },
  opts = { cmd = { "agy" }, width = 0.4 },
}
```

命令：`:AgyOpen`、`:AgyToggle`、`:AgyContinue`、`:AgySendPath`、`:'<,'>AgySendSelection`、`:'<,'>AgySendReference`、`:AgySendContent`（默认整个文件，也可指定范围）。

## 验证

`nvim --headless -u NONE -l tests/smoke.lua`，在插件根目录运行。测试使用真实 Snacks 终端和模拟 CLI，不请求模型、不修改 agy 认证信息。默认读取 `~/.local/share/nvim/lazy/snacks.nvim`；其他安装位置可通过 `SNACKS_PATH` 指定。测试依赖系统 `python3`。
