local function is_fallback_image_terminal()
  if not (Snacks and Snacks.image) then
    return false
  end
  local ok_env, env = pcall(Snacks.image.terminal.env)
  return ok_env and env and env.supported and not env.placeholders
end

local function has_visible_image_window()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].filetype == "image" then
      return true
    end
  end
  return false
end

local function clear_terminal_images()
  if not (Snacks and Snacks.image) then
    return
  end
  pcall(Snacks.image.doc.hover_close)
  pcall(Snacks.image.placement.clean)
  pcall(Snacks.image.image.clear)
  pcall(Snacks.image.terminal.request, { a = "d", d = "A" })
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].filetype == "image" then
      vim.b[buf].snacks_image_needs_reattach = true
    end
  end
  vim.cmd("redraw!")
end

return {
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>uX",
        clear_terminal_images,
        desc = "Clear terminal images",
      },
    },
    opts = function(_, opts)
      opts.image = vim.tbl_deep_extend("force", opts.image or {}, {
        enabled = true,
        doc = {
          -- WezTerm can preview image files, but does not support Snacks'
          -- inline placeholders. Prefer a floating preview there.
          inline = false,
          float = true,
          max_width = 80,
          max_height = 40,
        },
      })
      opts.terminal = opts.terminal or {}
      opts.terminal.win = opts.terminal.win or {}
      opts.terminal.win.keys = opts.terminal.win.keys or {}
      opts.terminal.win.keys.term_normal = {
        "<esc>",
        function(self)
          self.esc_timer = self.esc_timer or (vim.uv or vim.loop).new_timer()
          if self.esc_timer:is_active() then
            self.esc_timer:stop()
            self:hide()
            return ""
          end
          self.esc_timer:start(300, 0, function() end)
          return "<esc>"
        end,
        mode = "t",
        expr = true,
        desc = "Double escape to hide terminal",
      }
    end,
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          local ok, actions = pcall(require, "snacks.picker.actions")
          if not ok or actions._bayes_safe_jump_patch then
            return
          end

          local picker_util = require("snacks.picker.util")
          local fallback_cmd = {
            split = "split",
            vsplit = "vsplit",
            tab = "tabedit",
            drop = "drop",
            tabdrop = "tab drop",
          }

          local function focus_picker_target(picker)
            if picker.opts.jump.close then
              picker:close()
            else
              vim.api.nvim_set_current_win(picker.main)
            end
          end

          -- Feed an Ex command as user input so Neovim can show the built-in
          -- swap-file prompt instead of raising E325 back into Lua.
          local function open_from_cmdline(cmd, path)
            local keys =
              vim.api.nvim_replace_termcodes(":" .. cmd .. " " .. vim.fn.fnameescape(path) .. "<CR>", true, false, true)
            vim.schedule(function()
              vim.cmd.redraw()
              vim.api.nvim_input(keys)
            end)
          end

          local original_jump = actions.jump
          actions.jump = function(picker, item, action)
            local ok_jump, err = pcall(original_jump, picker, item, action)
            if ok_jump then
              return
            end

            local msg = tostring(err)
            local stale_buffer = msg:find("Vim%(buffer%):E86", 1, false) or msg:find("Vim%(buffer%):E939", 1, false)
            local swap_attention = msg:find("E325:", 1, false)
            if not stale_buffer and not swap_attention then
              error(err)
            end

            local items = picker:selected({ fallback = true })
            local target = items[1]
            local path = target and picker_util.path(target)
            if not path then
              Snacks.notify.error("Selected item could not be opened")
              return
            end

            focus_picker_target(picker)

            local fallback = fallback_cmd[action and action.cmd or ""] or "edit"

            if swap_attention then
              open_from_cmdline(fallback, path)
              return
            end

            local ok_open = pcall(vim.cmd, ("%s %s"):format(fallback, vim.fn.fnameescape(path)))
            if not ok_open then
              Snacks.notify.error("Selected item could not be opened")
            end
          end

          actions._bayes_safe_jump_patch = true
        end,
      })

      local image_cleanup_group = vim.api.nvim_create_augroup("user_snacks_image_cleanup", { clear = true })

      local function schedule_image_cleanup(buf)
        if buf and vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].filetype == "image" then
          vim.b[buf].snacks_image_needs_reattach = true
        end
        vim.schedule(function()
          if is_fallback_image_terminal() and not has_visible_image_window() then
            clear_terminal_images()
          end
        end)
      end

      vim.api.nvim_create_autocmd({ "BufHidden", "BufWinLeave", "BufDelete", "BufWipeout" }, {
        group = image_cleanup_group,
        callback = function(ev)
          if vim.api.nvim_buf_is_valid(ev.buf) and vim.bo[ev.buf].filetype == "image" then
            schedule_image_cleanup(ev.buf)
          end
        end,
      })

      vim.api.nvim_create_autocmd("WinClosed", {
        group = image_cleanup_group,
        callback = function(ev)
          local win = tonumber(ev.match)
          local buf = (win and vim.api.nvim_win_is_valid(win)) and vim.api.nvim_win_get_buf(win) or ev.buf
          if buf and vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].filetype == "image" then
            schedule_image_cleanup(buf)
          end
        end,
      })

      vim.api.nvim_create_autocmd("BufWinEnter", {
        group = image_cleanup_group,
        callback = function(ev)
          if
            vim.api.nvim_buf_is_valid(ev.buf)
            and vim.bo[ev.buf].filetype == "image"
            and vim.b[ev.buf].snacks_image_needs_reattach
            and is_fallback_image_terminal()
          then
            vim.b[ev.buf].snacks_image_needs_reattach = false
            vim.schedule(function()
              if vim.api.nvim_buf_is_valid(ev.buf) and vim.fn.bufwinnr(ev.buf) ~= -1 then
                pcall(Snacks.image.buf.attach, ev.buf)
              end
            end)
          end
        end,
      })
    end,
  },
}
