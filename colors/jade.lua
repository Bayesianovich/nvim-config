-- 翡翠：沿用 Tokyo Night 的插件高亮，只在加载 jade 时修改配色。
require("tokyonight").load({
  style = "moon",
  cache = false, -- 不与原版 moon 共用高亮缓存
  transparent = true,
  styles = {
    comments = { italic = false },
    keywords = { italic = false, bold = true },
  },
  on_colors = function(c)
    c.fg = "#e2f4ed"
    c.fg_dark = "#b3cec6"
    c.fg_float = c.fg
    c.fg_sidebar = c.fg_dark
    c.bg_highlight = "#213c36"
    c.bg_visual = "#365a52"
    c.bg_search = "#69532e"
    c.bg_popup = "#182d29"
    c.bg_statusline = "#142824"
    c.border_highlight = "#62b899"

    c.magenta = "#60edb1" -- 声明和控制流
    c.purple = c.magenta
    c.cyan = c.magenta
    c.blue = "#80e4f0" -- 函数
    c.blue1 = "#a5cbff" -- 类型
    c.blue5 = "#a9ded4" -- 运算符
    c.green1 = "#89e3bf" -- 成员
    c.green = "#d4ec97" -- 字符串
    c.orange = "#ffb58c" -- 数值
    c.yellow = "#ffda91" -- 参数和文档字符串
    c.comment = "#b9efcf"
  end,
  on_highlights = function(hl, c)
    -- 只给注释文字加底，行首缩进和其余代码仍能透出 WezTerm 壁纸。
    hl.Comment = { fg = c.comment, bg = "#19352d" }
    hl["@comment.documentation"] = "Comment"
  end,
})
vim.g.colors_name = "jade"
