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
    c.bg_highlight = "#00535e" -- 当前行保留语法前景色
    c.bg_visual = "#00e5ee" -- 选区和跳转落点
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

    -- 亮青底配深色字，避免浅色语法高亮在选区里看不清。
    hl.Visual = { fg = "#06282e", bg = c.bg_visual }
    hl.VisualNOS = "Visual"
    hl.AerialLine = "Visual" -- 大纲当前项和跳转时的短暂高亮
    hl.QuickFixLine = "Visual"
    hl.IncSearch = "Visual"
    hl.WildMenu = "Visual"

    -- 文件选择器和代码预览会叠加自己的文字颜色。
    hl.SnacksPickerListCursorLine = { bg = "#00616c" }
    hl.SnacksPickerPreviewCursorLine = "SnacksPickerListCursorLine"
  end,
})
vim.g.colors_name = "jade"
