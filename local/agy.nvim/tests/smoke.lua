local plugin = vim.fn.getcwd()
vim.opt.rtp:prepend(vim.env.SNACKS_PATH or vim.fn.expand("~/.local/share/nvim/lazy/snacks.nvim"))
vim.opt.rtp:prepend(plugin)
vim.o.swapfile = false
vim.o.autoread = true
vim.o.hidden = true
require("snacks").setup({})
local messages = {}
vim.notify = function(message)
  messages[#messages + 1] = message
end
local tmp = vim.fn.tempname()
local project = tmp .. "/project with spaces"
local other = tmp .. "/other"
vim.fn.mkdir(project .. "/.git", "p")
vim.fn.mkdir(other .. "/.git", "p")
local path = project .. "/中文 file.lua"
vim.fn.writefile({ "first", "```", "第三行" }, path)
local log = tmp .. "/input.bin"
local agy = require("agy")
agy.setup({ cmd = { "python3", plugin .. "/tests/fixture.py", log } })

local function read(file)
  local f = io.open(file, "rb")
  if not f then
    return ""
  end
  local value = f:read("*a")
  f:close()
  return value
end

local function wait(predicate)
  assert(vim.wait(3000, predicate, 10), "timed out")
end

local function ready(term)
  wait(function()
    return table.concat(vim.api.nvim_buf_get_lines(term.buf, 0, -1, false), "\n"):find("AGY_TEST_READY", 1, true)
  end)
end

local jobs = {}
local checks = 0
local function check(value, message)
  assert(value, message)
  checks = checks + 1
end

local ok, err = xpcall(function()
  vim.cmd.edit(vim.fn.fnameescape(path))
  local editor = vim.api.nvim_get_current_win()
  local buffer = vim.api.nvim_get_current_buf()
  local function source()
    vim.cmd.stopinsert()
    vim.api.nvim_set_current_win(editor)
    vim.api.nvim_set_current_buf(buffer)
  end

  -- The first send opens the CLI without feeding a login/trust dialog.
  vim.cmd.AgySendPath()
  local term = agy.open()
  jobs[#jobs + 1] = vim.b[term.buf].terminal_job_id
  ready(term)
  check(read(log) == "", "first send must not type into startup prompts")
  check(vim.json.decode(read(tmp .. "/input.json")).cwd == project, "Git root is CLI cwd")

  agy.toggle()
  check(not term:valid() and vim.fn.jobwait({ jobs[1] }, 0)[1] == -1, "hiding preserves process")
  source()
  check(agy.open() == term, "reopening reuses session")
  source()
  vim.cmd.AgySendPath()
  local expected = "\27[200~File: " .. vim.json.encode(path) .. "\n\27[201~"
  wait(function()
    return read(log) == expected
  end)
  check(vim.api.nvim_get_current_buf() == term.buf, "sending focuses terminal")

  source()
  vim.cmd("2,3AgySendSelection")
  expected = expected
    .. "\27[200~File: "
    .. vim.json.encode(path)
    .. "\nLines: 2-3\n````\n```\n第三行\n````\n\27[201~"
  wait(function()
    return read(log) == expected
  end)
  check(read(log):sub(-6) == "\27[201~", "multiline paste never appends Enter")

  source()
  vim.api.nvim_buf_set_lines(buffer, 0, 1, false, { "unsaved" })
  vim.cmd.AgySendPath()
  check(messages[#messages]:find("未保存", 1, true), "path send rejects unsaved content")
  check(read(log) == expected, "rejected path is not transmitted")
  vim.cmd.AgySendContent()
  expected = expected
    .. "\27[200~File: "
    .. vim.json.encode(path)
    .. "\nLines: 1-3\n````\nunsaved\n```\n第三行\n````\n\27[201~"
  wait(function()
    return read(log) == expected
  end)

  source()
  vim.api.nvim_buf_set_lines(buffer, 0, 1, false, { "bad\27[201~" })
  vim.cmd.AgySendContent()
  check(messages[#messages]:find("控制字符", 1, true), "paste delimiters cannot be injected")
  check(read(log) == expected, "unsafe content is not transmitted")

  vim.api.nvim_buf_set_lines(buffer, 0, 1, false, { "saved" })
  vim.cmd.write()
  vim.cmd("2,3AgySendReference")
  expected = expected .. "\27[200~File: " .. vim.json.encode(path) .. "\nLines: 2-3\n\27[201~"
  wait(function()
    return read(log) == expected
  end)
  check(agy.continue() == term, "continue does not replace a running session")

  vim.fn.writefile({ "external edit" }, path)
  source()
  -- :checktime is deferred inside -l scripts until a typed command is processed.
  vim.api.nvim_feedkeys(vim.keycode("<Esc>:checktime<CR>"), "xt", false)
  wait(function()
    return vim.api.nvim_buf_get_lines(buffer, 0, 1, false)[1] == "external edit"
  end)
  check(vim.api.nvim_buf_get_lines(buffer, 0, 1, false)[1] == "external edit", "reload clean buffer")
  vim.api.nvim_buf_set_lines(buffer, 0, 1, false, { "keep my edit" })
  agy.open()
  vim.fn.writefile({ "another external edit" }, path)
  source()
  check(vim.api.nvim_buf_get_lines(buffer, 0, 1, false)[1] == "keep my edit", "preserve dirty buffer")

  vim.fn.jobstop(jobs[1])
  wait(function()
    return vim.fn.jobwait({ jobs[1] }, 0)[1] ~= -1
  end)
  local resumed = agy.continue()
  jobs[#jobs + 1] = vim.b[resumed.buf].terminal_job_id
  ready(resumed)
  check(vim.json.decode(read(tmp .. "/input.json")).args[1] == "--continue", "continue flag is passed")

  source()
  vim.cmd.edit(vim.fn.fnameescape(other .. "/second.lua"))
  local second = agy.open()
  jobs[#jobs + 1] = vim.b[second.buf].terminal_job_id
  ready(second)
  check(second ~= resumed and vim.b[second.buf].agy_root == other, "projects get separate sessions")
  agy.toggle()
  check(not second:valid(), "toggle in terminal resolves its project")

  source()
  vim.cmd.enew()
  vim.cmd.AgySendPath()
  check(messages[#messages]:find("文件名", 1, true), "unnamed buffers are rejected")
end, debug.traceback)

for _, job in ipairs(jobs) do
  pcall(vim.fn.jobstop, job)
end
vim.fn.delete(tmp, "rf")
if not ok then
  io.stderr:write(err .. "\n")
  vim.cmd("cquit 1")
end
print(("agy.nvim: %d checks passed (real Snacks + mock CLI)"):format(checks))
vim.cmd("qa!")
