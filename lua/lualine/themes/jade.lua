-- 为透明窗口显式设置状态栏文字和底色，避免自动取色时对比度过低。
local function mode(accent)
  return {
    a = { fg = "#102a23", bg = accent, gui = "bold" },
    b = { fg = accent, bg = "#213c36" },
    c = { fg = "#e2f4ed", bg = "#142824" },
  }
end

return {
  normal = mode("#60edb1"),
  insert = mode("#80e4f0"),
  visual = mode("#ffda91"),
  replace = mode("#ff939a"),
  command = mode("#d4ec97"),
  terminal = mode("#89e3bf"),
  inactive = mode("#b3cec6"),
}
