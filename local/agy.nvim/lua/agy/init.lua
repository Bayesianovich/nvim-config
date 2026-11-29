local M = {}
local config = { cmd = { "agy" }, width = 0.4 }
local sessions = {}

local function notify(message, level)
  vim.notify(message, level or vim.log.levels.WARN, { title = "agy.nvim" })
end

local function root()
  if vim.b.agy_root then
    return vim.b.agy_root
  end
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" or vim.bo.buftype ~= "" then
    path = vim.fn.getcwd()
  end
  return vim.fs.root(path, ".git") or vim.fn.getcwd()
end

local function running(cwd)
  local term = sessions[cwd]
  if term and term:buf_valid() then
    local job = vim.b[term.buf].terminal_job_id
    if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
      return term, job
    end
  end
end

local function open(cwd, continue)
  local term = running(cwd)
  if term then
    term:show()
    term:focus()
    vim.cmd.startinsert()
    return term, false
  end
  if vim.fn.executable(config.cmd[1]) ~= 1 then
    notify("找不到命令：" .. config.cmd[1], vim.log.levels.ERROR)
    return
  end
  if sessions[cwd] and sessions[cwd]:buf_valid() then
    sessions[cwd]:close()
  end
  local cmd = vim.deepcopy(config.cmd)
  if continue then
    cmd[#cmd + 1] = "--continue"
  end
  local ok, result = pcall(require("snacks").terminal.open, cmd, {
    cwd = cwd,
    auto_close = false,
    win = {
      position = "right",
      width = config.width,
      wo = { winbar = "Antigravity · " .. cwd:gsub("%%", "%%%%") },
    },
  })
  if not ok then
    notify(tostring(result), vim.log.levels.ERROR)
    return
  end
  sessions[cwd] = result
  vim.b[result.buf].agy_root = cwd
  return result, true
end

function M.open()
  return open(root())
end

function M.toggle()
  local cwd = root()
  local term = running(cwd)
  if term and term:valid() then
    vim.cmd.stopinsert()
    term:hide()
  else
    open(cwd)
  end
end

function M.continue()
  local cwd = root()
  if running(cwd) then
    notify("当前项目已有运行中的 agy，会聚焦现有会话。", vim.log.levels.INFO)
  end
  return open(cwd, true)
end

local function send(text)
  -- Terminal control bytes must never be interpreted as keystrokes or paste delimiters.
  if text:find("[%z\1-\8\11\12\14-\31\127]") then
    notify("内容包含终端控制字符，未发送。", vim.log.levels.ERROR)
    return
  end
  local cwd = root()
  local term, job = running(cwd)
  if not term then
    if open(cwd) then
      notify("请先完成 agy 登录/目录信任提示，再回到文件重新发送。", vim.log.levels.INFO)
    end
    return
  end
  -- Bracketed paste preserves multiline input without submitting the prompt.
  local ok, err = pcall(vim.fn.chansend, job, "\27[200~" .. text .. "\27[201~")
  if not ok then
    notify(tostring(err), vim.log.levels.ERROR)
    return
  end
  term:show()
  term:focus()
  vim.cmd.startinsert()
end

function M.send(kind, first, last)
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" or vim.bo.buftype ~= "" then
    notify("请在有文件名的普通缓冲区中发送。")
    return
  end
  if (kind == "path" or kind == "reference") and vim.bo.modified then
    notify("文件有未保存修改，请先保存，或使用 AgySendContent 发送缓冲区内容。")
    return
  end
  local header = "File: " .. vim.json.encode(path)
  if kind == "path" then
    send(header .. "\n")
    return
  end
  first = first or 1
  last = last or vim.api.nvim_buf_line_count(0)
  header = header .. ("\nLines: %d-%d"):format(first, last)
  if kind == "reference" then
    send(header .. "\n")
    return
  end
  local content = table.concat(vim.api.nvim_buf_get_lines(0, first - 1, last, false), "\n")
  local fence = "```"
  while content:find(fence, 1, true) do
    fence = fence .. "`"
  end
  send(header .. "\n" .. fence .. "\n" .. content .. "\n" .. fence .. "\n")
end

function M.setup(opts)
  config = vim.tbl_deep_extend("force", config, opts or {})
  vim.api.nvim_create_user_command("AgyOpen", M.open, {})
  vim.api.nvim_create_user_command("AgyToggle", M.toggle, {})
  vim.api.nvim_create_user_command("AgyContinue", M.continue, {})
  vim.api.nvim_create_user_command("AgySendPath", function()
    M.send("path")
  end, {})
  for name, kind in pairs({ Selection = "selection", Reference = "reference", Content = "content" }) do
    vim.api.nvim_create_user_command("AgySend" .. name, function(args)
      M.send(kind, args.line1, args.line2)
    end, { range = kind == "content" and "%" or true })
  end
  local group = vim.api.nvim_create_augroup("agy_reload", { clear = true })
  vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained" }, {
    group = group,
    callback = function()
      if next(sessions) and vim.bo.buftype == "" and not vim.bo.modified then
        vim.cmd.checktime()
      end
    end,
  })
end

return M
