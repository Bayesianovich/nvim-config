-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local terminal_context_group = vim.api.nvim_create_augroup("user_terminal_context", { clear = true })
local function buffer_directory(buf)
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then
    return nil
  end
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" then
    return nil
  end
  return vim.fn.isdirectory(name) == 1 and name or vim.fs.dirname(name)
end

vim.api.nvim_create_autocmd("BufEnter", {
  group = terminal_context_group,
  callback = function(event)
    if buffer_directory(event.buf) then
      vim.t.terminal_context_buf = event.buf
    end
  end,
})

local function terminal_directory()
  local current = vim.api.nvim_get_current_buf()
  -- Reuse the creation directory while inside a terminal. Its temporary
  -- buffer must never replace the file context or change the terminal ID.
  local terminal = vim.b[current].snacks_terminal
  if terminal and terminal.cwd then
    return terminal.cwd
  end
  local directory = buffer_directory(current)
  if directory then
    return directory
  end
  local previous = vim.t.terminal_context_buf
  if previous then
    directory = buffer_directory(previous)
  end
  return directory or vim.fn.getcwd()
end

local function toggle_floating_terminal()
  Snacks.terminal.toggle(nil, {
    cwd = terminal_directory(),
    count = 2,
    win = {
      position = "float",
      border = "rounded",
      width = 0.8,
      height = 0.8,
    },
  })
end

local function toggle_right_terminal()
  Snacks.terminal.toggle(nil, {
    cwd = terminal_directory(),
    count = 3,
    win = {
      position = "right",
      width = 0.42,
    },
  })
end

local function toggle_default_terminal()
  Snacks.terminal.toggle(nil, { cwd = terminal_directory(), count = 1 })
end

local function resize_terminal_window(cmd)
  return function()
    vim.cmd("stopinsert")
    vim.cmd(cmd)
    vim.cmd("startinsert")
  end
end

vim.keymap.set({ "n", "t" }, "<leader>2", toggle_floating_terminal, { desc = "Floating Terminal (Center)" })
vim.keymap.set({ "n", "t" }, "<leader>3", toggle_right_terminal, { desc = "Terminal (Right Split)" })
vim.keymap.set({ "n", "t" }, "<C-/>", toggle_default_terminal, { desc = "Terminal (File Directory)" })
vim.keymap.set({ "n", "t" }, "<C-_>", toggle_default_terminal, { desc = "which_key_ignore" })
vim.keymap.set("t", "<C-Up>", resize_terminal_window("resize +2"), { desc = "Increase Window Height" })
vim.keymap.set("t", "<C-Down>", resize_terminal_window("resize -2"), { desc = "Decrease Window Height" })
vim.keymap.set("t", "<C-Left>", resize_terminal_window("vertical resize -2"), { desc = "Decrease Window Width" })
vim.keymap.set("t", "<C-Right>", resize_terminal_window("vertical resize +2"), { desc = "Increase Window Width" })

vim.keymap.set("n", "<leader>gg", function()
  Snacks.lazygit.open()
end, { desc = "Lazygit" })

pcall(vim.keymap.del, "n", "gx")
pcall(vim.keymap.del, "x", "gx")

vim.keymap.set("n", "gx", function()
  require("config.platform").open()
end, { desc = "Open filepath or URI under cursor" })

vim.keymap.set("x", "gx", function()
  local region = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
  if #region ~= 1 then
    vim.notify("Select a single filepath or URI", vim.log.levels.WARN)
    return
  end

  require("config.platform").open(vim.trim(region[1]))
end, { desc = "Open selected filepath or URI" })

-- Shared everyday keys with Doom Emacs.
vim.keymap.set("n", "<leader>cR", function()
  require("config.cpp").run()
end, { desc = "Compile and run C++" })
vim.keymap.set("n", "<leader>fN", function()
  Snacks.rename.rename_file()
end, { desc = "Rename file" })
vim.keymap.set("n", "<leader>sp", function()
  Snacks.picker.grep({ cwd = vim.fn.stdpath("config") })
end, { desc = "Search configuration" })
vim.keymap.set("n", "<leader>Pp", function()
  Snacks.picker.projects()
end, { desc = "Projects" })
vim.keymap.set("n", "<leader>Pf", function()
  Snacks.picker.files({ cwd = LazyVim.root() })
end, { desc = "Project files" })
vim.keymap.set("n", "<leader>Ps", "<cmd>wall<cr>", { desc = "Save all files" })

-- Ctrl + Left Click on a file:line path inside Neovim terminal buffers
local function open_file_under_mouse_in_terminal()
  local pos = vim.fn.getmousepos()
  if not pos or pos.winid == 0 or pos.line == 0 then
    return
  end

  local buf = vim.api.nvim_win_get_buf(pos.winid)
  if vim.bo[buf].buftype ~= "terminal" then
    return
  end

  local lines = vim.api.nvim_buf_get_lines(buf, pos.line - 1, pos.line, false)
  local line_text = lines[1]
  if not line_text or line_text == "" then
    return
  end

  local col = math.min(math.max(pos.column, 1), #line_text)
  local is_path_char = function(c)
    return c:match("[%w%._/%-%~:#]") ~= nil
  end

  local s = col
  while s > 1 and is_path_char(line_text:sub(s - 1, s - 1)) do
    s = s - 1
  end
  local e = col
  while e < #line_text and is_path_char(line_text:sub(e + 1, e + 1)) do
    e = e + 1
  end

  local token = line_text:sub(s, e):gsub("^file://", ""):gsub("[:%.]+$", "")
  if token == "" then
    return
  end

  local line_num = token:match("#L(%d+)")
  local path = token:gsub("#.*$", "")
  if not line_num then
    local p, l = path:match("^(.-):(%d+)[%d%-:]*$")
    if p and l then
      path = p
      line_num = l
    end
  end

  local candidates = {}
  local seen_dirs = {}
  local function add_base_dir(dir)
    if not dir or dir == "" then
      return
    end
    dir = vim.fs.normalize(dir)
    if not seen_dirs[dir] then
      seen_dirs[dir] = true
      table.insert(candidates, dir .. "/" .. path)
    end
    for parent in vim.fs.parents(dir) do
      if not seen_dirs[parent] then
        seen_dirs[parent] = true
        table.insert(candidates, parent .. "/" .. path)
      end
    end
  end

  if path:sub(1, 2) == "~/" then
    table.insert(candidates, vim.fn.expand(path))
  elseif path:sub(1, 1) == "/" then
    table.insert(candidates, path)
  else
    -- 1. Terminal's live process cwd (handles `cd` inside terminal on Linux)
    local ok_pid, pid = pcall(vim.fn.jobpid, vim.bo[buf].channel)
    if ok_pid and pid and pid > 0 then
      local live_cwd = vim.uv.fs_readlink("/proc/" .. pid .. "/cwd")
      add_base_dir(live_cwd)
    end
    -- 2. Snacks terminal initial cwd
    local term_info = vim.b[buf].snacks_terminal
    if term_info and term_info.cwd then
      add_base_dir(term_info.cwd)
    end
    -- 3. LazyVim project root & Neovim cwd
    local ok_root, root = pcall(LazyVim.root)
    if ok_root then
      add_base_dir(root)
    end
    add_base_dir(vim.fn.getcwd())
    -- 4. Current normal code windows' buffer directories
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      local wbuf = vim.api.nvim_win_get_buf(win)
      add_base_dir(buffer_directory(wbuf))
    end
  end

  local full_path = nil
  for _, candidate in ipairs(candidates) do
    local stat = vim.uv.fs_stat(candidate)
    if stat and stat.type == "file" then
      full_path = candidate
      break
    end
  end

  -- Fallback: if only a filename (e.g. `yolov1.py`) was clicked, match already-loaded buffers
  if not full_path and not path:find("/", 1, true) then
    for _, b in ipairs(vim.api.nvim_list_bufs()) do
      local bname = vim.api.nvim_buf_get_name(b)
      if bname ~= "" and vim.fs.basename(bname) == path and vim.uv.fs_stat(bname) then
        full_path = bname
        break
      end
    end
  end

  if not full_path then
    vim.notify("File not found: " .. path, vim.log.levels.WARN)
    return
  end

  vim.cmd("stopinsert")

  -- Prefer an existing normal code window instead of replacing the terminal split
  local target_win = nil
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local wbuf = vim.api.nvim_win_get_buf(win)
    if vim.bo[wbuf].buftype == "" then
      target_win = win
      break
    end
  end

  if target_win then
    vim.api.nvim_set_current_win(target_win)
  else
    vim.cmd("vsplit")
    target_win = vim.api.nvim_get_current_win()
  end

  vim.cmd.edit(vim.fn.fnameescape(full_path))
  if line_num then
    local target_line = math.min(tonumber(line_num) or 1, vim.api.nvim_buf_line_count(0))
    vim.api.nvim_win_set_cursor(target_win, { math.max(target_line, 1), 0 })
    vim.cmd("normal! zz")
  end
end

vim.api.nvim_create_autocmd("TermOpen", {
  group = terminal_context_group,
  callback = function(event)
    vim.keymap.set(
      { "n", "t" },
      "<C-LeftMouse>",
      open_file_under_mouse_in_terminal,
      { buffer = event.buf, silent = true, desc = "Open file:line under mouse in code window" }
    )
  end,
})
