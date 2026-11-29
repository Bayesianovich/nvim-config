return {
  {
    "pittcat/codex.nvim",
    dependencies = {
      "folke/snacks.nvim",
      {
        "Cannon07/code-preview.nvim",
        opts = {
          diff = { layout = "tab" },
          neo_tree = { enabled = false },
          keys = { close_all = "<leader>aoq" },
        },
      },
    },
    lazy = true,
    cmd = {
      "CodexOpen",
      "CodexToggle",
      "CodexSendPath",
      "CodexSendSelection",
      "CodexSendReference",
      "CodexSendContent",
    },
    keys = {
      { "<leader>ao", nil, desc = "Codex" },
      {
        "<leader>aoc",
        function()
          vim.cmd("CodexToggle")
        end,
        desc = "Toggle Codex",
        mode = { "n", "t" },
      },
      {
        "<leader>aof",
        function()
          local terminal = require("codex.terminal")
          local buf = terminal.get_active_terminal_bufnr()
          local job = buf and vim.b[buf].terminal_job_id
          if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
            terminal.ensure_visible()
            local win = vim.fn.win_findbuf(buf)[1]
            if win then
              vim.api.nvim_set_current_win(win)
              vim.cmd.startinsert()
            end
          else
            vim.cmd("CodexOpen")
          end
        end,
        desc = "Focus Codex",
        mode = { "n", "t" },
      },
      {
        "<leader>aob",
        function()
          vim.cmd("CodexSendPath")
        end,
        desc = "Add current buffer",
      },
      {
        "<leader>aos",
        ":'<,'>CodexSendSelection<CR>",
        mode = "x",
        desc = "Send selection",
      },
      {
        "<leader>aor",
        ":'<,'>CodexSendReference<CR>",
        mode = "x",
        desc = "Send reference",
      },
      {
        "<leader>aoC",
        ":'<,'>CodexSendContent<CR>",
        mode = "x",
        desc = "Send content",
      },
    },
    opts = {
      -- Keep the review policy scoped to Codex sessions launched from Neovim.
      extra_args = { "--profile", "nvim-review", "--sandbox", "read-only", "--ask-for-approval", "on-request" },
      env = { NVIM_LISTEN_ADDRESS = vim.v.servername },
      terminal = {
        provider = "snacks",
        direction = "vertical",
        position = "right",
        size = 0.4,
      },
      terminal_bridge = {
        path_format = "rel",
        path_prefix = "@",
        auto_attach = true,
        selection_mode = "reference",
      },
      focus_after_send = false,
    },
  },
}
