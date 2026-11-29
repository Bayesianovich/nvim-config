return {
  {
    "leoluz/nvim-dap-go",
    ft = "go",
    dependencies = {
      "mfussenegger/nvim-dap",
    },
    opts = {
      delve = {
        -- On Windows delve must be run attached or it crashes.
        detached = vim.fn.has("win32") == 0,
      },
    },
    config = function(_, opts)
      require("dap-go").setup(opts)
    end,
  },

  {
    "mfussenegger/nvim-dap-python",
    ft = "python",
    dependencies = {
      "mfussenegger/nvim-dap",
    },
    config = function()
      -- Keep the adapter separate from the project's Python environment.
      require("dap-python").setup("debugpy-adapter")
    end,
  },
}
