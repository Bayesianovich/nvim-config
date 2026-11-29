return {
  {
    dir = vim.fn.stdpath("config") .. "/local/agy.nvim",
    name = "agy.nvim",
    dependencies = { "folke/snacks.nvim" },
    cmd = {
      "AgyOpen",
      "AgyToggle",
      "AgyContinue",
      "AgySendPath",
      "AgySendSelection",
      "AgySendReference",
      "AgySendContent",
    },
    keys = {
      { "<leader>ag", nil, desc = "Antigravity" },
      { "<leader>agc", "<cmd>AgyToggle<cr>", desc = "Toggle agy", mode = { "n", "t" } },
      { "<leader>agf", "<cmd>AgyOpen<cr>", desc = "Focus agy", mode = { "n", "t" } },
      { "<leader>agC", "<cmd>AgyContinue<cr>", desc = "Continue agy" },
      { "<leader>agb", "<cmd>AgySendPath<cr>", desc = "Send file to agy" },
      { "<leader>ags", ":'<,'>AgySendSelection<cr>", desc = "Send selected lines to agy", mode = "x" },
      { "<leader>agr", ":'<,'>AgySendReference<cr>", desc = "Send line reference to agy", mode = "x" },
      { "<leader>agB", "<cmd>AgySendContent<cr>", desc = "Send buffer to agy" },
    },
    opts = {},
  },
}
