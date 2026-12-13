-- 只处理光标所在的 [说明](源码路径:行号)，同一行可以有多个链接。
local function source_link()
  local col = vim.fn.col(".")
  for first, target, after in vim.api.nvim_get_current_line():gmatch("()%b[](%b())()") do
    if first <= col and col < after then
      local path, row = target:sub(2, -2):match("^(.+):(%d+)$")
      if path and not path:match("^%a[%w+.-]*://") then
        if not vim.startswith(path, "/") then
          path = vim.fs.joinpath(vim.fn.expand("%:p:h"), path)
        end
        return vim.fs.normalize(path), tonumber(row)
      end
    end
  end
end

vim.keymap.set("n", "<CR>", function()
  local path, row = source_link()
  if not path then
    return vim.cmd("normal! " .. vim.v.count1 .. "+")
  end
  if vim.fn.filereadable(path) ~= 1 then
    return vim.notify("无法读取源码文件 " .. path, vim.log.levels.WARN)
  end

  -- 只复用这份文档窗口自己打开的分屏。
  local doc = vim.api.nvim_get_current_win()
  local right = vim.w.markdown_source_win
  if right and vim.fn.win_id2win(right) > 0 then
    vim.api.nvim_set_current_win(right)
  else
    vim.cmd("rightbelow vsplit")
    vim.w[doc].markdown_source_win = vim.api.nvim_get_current_win()
  end
  vim.cmd.edit({ args = { path } })
  vim.api.nvim_win_set_cursor(0, { math.max(1, math.min(row, vim.api.nvim_buf_line_count(0))), 0 })
  vim.cmd("normal! zvzz")
end, { buffer = true, desc = "在右侧打开 Markdown 源码链接" })
