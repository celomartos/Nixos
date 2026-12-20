{
  config,
  lib,
  ...
}:

{
  config = lib.mkIf config.userSettings.nixvim.enable {
    programs.nixvim = {
      extraConfigLua = ''
        local external_file_changes = vim.api.nvim_create_augroup("external_file_changes", { clear = true })

        vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
          group = external_file_changes,
          desc = "Reload externally changed, unmodified buffers",
          command = "checktime",
        })

        -- Open the debugger panel when a session starts and close it when the session ends.
        local dap = require("dap")
        local dapui = require("dapui")

        local function close_debugger()
          dapui.close()
        end

        dap.listeners.after.event_initialized["dapui_config"] = function()
          dapui.open()
        end
        dap.listeners.before.event_terminated["dapui_config"] = close_debugger
        dap.listeners.before.event_exited["dapui_config"] = close_debugger
        dap.listeners.before.disconnect["dapui_config"] = close_debugger

        vim.keymap.set("n", "<leader>dc", dap.continue, { desc = "Start or continue debugging" })
        vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
        vim.keymap.set("n", "<leader>dB", function()
          dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
        end, { desc = "Set conditional breakpoint" })
        vim.keymap.set("n", "<leader>dn", dap.step_over, { desc = "Step over" })
        vim.keymap.set("n", "<leader>di", dap.step_into, { desc = "Step into" })
        vim.keymap.set("n", "<leader>do", dap.step_out, { desc = "Step out" })
        vim.keymap.set("n", "<leader>dq", function()
          dap.terminate()
          close_debugger()
        end, { desc = "Stop debugging" })
        vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "Toggle debugger panel" })
        vim.keymap.set({ "n", "v" }, "<leader>de", function()
          dapui.eval()
        end, { desc = "Evaluate expression under cursor" })
        vim.keymap.set("n", "<leader>dh", function()
          require("dap.ui.widgets").hover()
        end, { desc = "Inspect variable under cursor" })
        vim.keymap.set("n", "<leader>ds", function()
          local widgets = require("dap.ui.widgets")
          widgets.centered_float(widgets.scopes)
        end, { desc = "Inspect variables and scopes" })

        -- Add parentheses after accepting a function or method completion.
        local cmp_autopairs = require("nvim-autopairs.completion.cmp")
        require("cmp").event:on("confirm_done", cmp_autopairs.on_confirm_done())

        local ls = require("luasnip")
        local s = ls.snippet
        local t = ls.text_node
        local i = ls.insert_node

        ls.add_snippets("c", {
          s("main", {
            t({ "#include <stdio.h>", "", "int main(void) {", "  " }),
            i(1),
            t({ "", "  return 0;", "}" }),
            i(0),
          }),
        })

        ls.add_snippets("cpp", {
          s("main", {
            t({ "#include <iostream>", "", "int main() {", "  " }),
            i(1),
            t({ "", "  return 0;", "}" }),
            i(0),
          }),
        })

        -- Keep editor transparency while preserving each theme's foregrounds and styles.
        local transparent_groups = {
          "Normal",
          "NormalNC",
          "NormalFloat",
          "FloatBorder",
          "SignColumn",
          "EndOfBuffer",
          "NormalSB",
          "MsgArea",
          "MsgSeparator",
          "FloatTitle",
          "FloatFooter",
          "SnacksDashboardNormal",
          "SnacksPicker",
          "SnacksPickerNormal",
          "SnacksPickerBorder",
          "SnacksPickerTitle",
          "SnacksPickerFooter",
        }

        local function apply_transparency()
          for _, group in ipairs(transparent_groups) do
            local ok, highlights = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
            if ok then
              highlights.bg = "NONE"
              vim.api.nvim_set_hl(0, group, highlights)
            end
          end
        end

        vim.api.nvim_create_autocmd("ColorScheme", {
          desc = "Keep editor background transparent across colorschemes",
          callback = apply_transparency,
        })
        apply_transparency()

        local theme_state = vim.fn.stdpath("state") .. "/nixvim-colorscheme"
        local uv = vim.uv or vim.loop

        local function valid_theme_name(name)
          return type(name) == "string" and name:match("^[%w_.%-]+$") ~= nil
        end

        local function theme_available(name)
          if not valid_theme_name(name) then
            return false
          end
          return #vim.api.nvim_get_runtime_file("colors/" .. name .. ".lua", false) > 0
            or #vim.api.nvim_get_runtime_file("colors/" .. name .. ".vim", false) > 0
        end

        local function set_theme(name)
          if not theme_available(name) then
            return false, "colorscheme unavailable: " .. tostring(name)
          end
          local ok, err = pcall(function()
            vim.cmd.colorscheme(name)
          end)
          if not ok then
            return false, err
          end
          apply_transparency()
          return true
        end

        local function read_saved_theme()
          local fd = uv.fs_open(theme_state, "r", 0)
          if not fd then
            return nil
          end
          local stat = uv.fs_fstat(fd)
          local data = stat and stat.size <= 128 and uv.fs_read(fd, stat.size, 0) or nil
          uv.fs_close(fd)
          local name = data and data:match("^([%w_.%-]+)\n?$")
          return name and theme_available(name) and name or nil
        end

        local function save_theme(name)
          local state_dir = vim.fn.fnamemodify(theme_state, ":h")
          if vim.fn.mkdir(state_dir, "p", 448) == 0 and vim.fn.isdirectory(state_dir) == 0 then
            return false, "cannot create state directory: " .. state_dir
          end
          local temp = theme_state .. ".tmp." .. uv.os_getpid() .. "." .. uv.hrtime()
          local fd, err = uv.fs_open(temp, "wx", 384)
          if not fd then
            return false, err
          end
          local data = name .. "\n"
          local written, write_err = uv.fs_write(fd, data, 0)
          local ok = written == #data
          if not ok and not write_err then
            write_err = "short state write"
          end
          if ok and uv.fs_fsync then
            ok, write_err = uv.fs_fsync(fd)
          end
          uv.fs_close(fd)
          if not ok then
            uv.fs_unlink(temp)
            return false, write_err
          end
          local renamed, rename_err = uv.fs_rename(temp, theme_state)
          if not renamed then
            uv.fs_unlink(temp)
            return false, rename_err
          end
          return true
        end

        vim.api.nvim_create_user_command("NixvimThemePicker", function()
          local previous = vim.g.colors_name or "oxocarbon"
          Snacks.picker.colorschemes({
            confirm = function(picker, item)
              picker:close()
              if not item then
                return
              end
              picker.preview.state.colorscheme = nil
              vim.schedule(function()
                local applied, apply_err = set_theme(item.text)
                if not applied then
                  set_theme(previous)
                  vim.notify("Theme not applied: " .. tostring(apply_err), vim.log.levels.ERROR)
                  return
                end
                local saved, save_err = save_theme(item.text)
                if saved then
                  vim.notify("Theme selected: " .. item.text, vim.log.levels.INFO)
                else
                  vim.notify("Theme applied, but state save failed: " .. tostring(save_err), vim.log.levels.ERROR)
                end
              end)
            end,
          })
        end, { desc = "Preview and select Neovim colorscheme" })

        vim.api.nvim_create_autocmd("VimEnter", {
          once = true,
          desc = "Restore saved colorscheme after plugins load",
          callback = function()
            local saved = read_saved_theme()
            local ok = set_theme(saved or "oxocarbon")
            if not ok and saved then
              set_theme("oxocarbon")
            end
          end,
        })

        -- Restore the cursor to the last position used in an existing file.
        vim.api.nvim_create_autocmd("BufReadPost", {
          pattern = "*",
          callback = function(event)
            local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
            local line_count = vim.api.nvim_buf_line_count(event.buf)
            local win = vim.fn.bufwinid(event.buf)
            if mark[1] > 0 and mark[1] <= line_count and win ~= -1 and vim.api.nvim_win_is_valid(win) then
              pcall(vim.api.nvim_win_set_cursor, win, mark)
            end
          end,
        })

        -- Close the Trouble list with Escape without changing other buffers.
        vim.api.nvim_create_autocmd("FileType", {
          pattern = "trouble",
          callback = function(event)
            local buf = event.buf
            vim.schedule(function()
              if vim.api.nvim_buf_is_valid(buf) then
                vim.keymap.set("n", "<Esc>", function()
                  require("trouble").close()
                end, {
                  buffer = buf,
                  desc = "Close Trouble",
                  silent = true,
                })

                local win = vim.fn.bufwinid(buf)
                if win ~= -1 and vim.api.nvim_win_is_valid(win) then
                  vim.api.nvim_set_current_win(win)
                end
              end
            end)
          end,
        })

        -- Session persistence safety: exclude temporary paths and special panel buffers.
        local initial_cwd = vim.fn.getcwd()
        local function is_temporary_directory(path)
          return path == "/tmp" or path:match("^/tmp/") ~= nil or path == "/var/tmp" or path:match("^/var/tmp/") ~= nil
        end
        local persistence_paused = is_temporary_directory(initial_cwd)
        local persistence_manually_stopped = false
        local persistence_active = not persistence_paused
        if persistence_paused then
          pcall(function()
            require("persistence").stop()
          end)
        end
        vim.api.nvim_create_autocmd("DirChanged", {
          desc = "Toggle session persistence in temporary directories",
          callback = function(event)
            local paused = is_temporary_directory(vim.fn.getcwd())
            if paused == persistence_paused then return end
            persistence_paused = paused
            local should_be_active = not persistence_paused and not persistence_manually_stopped
            if should_be_active == persistence_active then return end
            persistence_active = should_be_active
            if not persistence_active then
              pcall(function() require("persistence").stop() end)
            else
              pcall(function() require("persistence").start() end)
            end
          end,
        })

        vim.api.nvim_create_autocmd("User", {
          pattern = "PersistenceSavePre",
          desc = "Close UI and special buffers before saving session",
          callback = function()
            pcall(function()
              local ok_dapui, dapui = pcall(require, "dapui")
              if ok_dapui then
                dapui.close()
              end
              local ok_trouble, trouble = pcall(require, "trouble")
              if ok_trouble and trouble.is_open() then
                trouble.close()
              end
            end)
          end,
        })

        vim.api.nvim_create_autocmd("User", {
          pattern = "PersistenceLoadPost",
          desc = "Restore highlights after loading session",
          callback = function()
            apply_transparency()
          end,
        })

        -- User commands for session persistence.
        vim.api.nvim_create_user_command("SessionRestore", function()
          require("persistence").load()
        end, { desc = "Restore session for current directory" })

        vim.api.nvim_create_user_command("SessionRestoreLast", function()
          require("persistence").load({ last = true })
        end, { desc = "Restore last session" })

        vim.api.nvim_create_user_command("SessionDelete", function()
          local persistence = require("persistence")
          local current_file = persistence.current()
          if vim.fn.filereadable(current_file) ~= 0 then
            vim.fn.delete(current_file)
          end
          local branch_file = persistence.current({ branch = false })
          if vim.fn.filereadable(branch_file) ~= 0 then
            vim.fn.delete(branch_file)
          end
          persistence_manually_stopped = true
          if persistence_active then persistence.stop(); persistence_active = false end
          vim.notify("Session deleted for current directory", vim.log.levels.INFO)
        end, { desc = "Delete session for current directory" })

      '';
    };
  };
}
