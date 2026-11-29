return {
  {
    "mrcjkb/rustaceanvim",
    version = "^8", -- Version 9 requires Neovim 0.12.
    lazy = false,
    opts = {
      server = {
        on_attach = function(_, bufnr)
          -- Keep the shared run key consistent with the C++ configuration.
          vim.keymap.set("n", "<leader>cR", function()
            vim.cmd.RustLsp("runnables")
          end, { desc = "Run Rust Target", buffer = bufnr })
          vim.keymap.set("n", "<leader>ca", function()
            vim.cmd.RustLsp("codeAction")
          end, { desc = "Rust Code Action", buffer = bufnr })
          vim.keymap.set("n", "<leader>dr", function()
            vim.cmd.RustLsp("debuggables")
          end, { desc = "Rust Debuggables", buffer = bufnr })
        end,
        default_settings = {
          ["rust-analyzer"] = {
            check = { command = "clippy" },
          },
        },
      },
    },
  },
}
