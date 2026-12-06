{
  config,
  lib,
  pkgs,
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

        -- Keep one small terminal panel available for shell commands and running code.
        local terminal_size = 10
        require("toggleterm").setup({
          size = terminal_size,
          direction = "horizontal",
          hide_numbers = true,
          persist_size = false,
          start_in_insert = true,
          close_on_exit = false,
        })

        local Terminal = require("toggleterm.terminal").Terminal
        local ide_terminal
        local function toggle_ide_terminal()
          ide_terminal:toggle(terminal_size, "horizontal")
        end

        ide_terminal = Terminal:new({
          count = 1,
          direction = "horizontal",
          hidden = true,
          close_on_exit = false,
          on_open = function(term)
            vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], {
              buffer = term.bufnr,
              desc = "Leave terminal input mode",
            })
            vim.keymap.set("t", "<leader>tt", toggle_ide_terminal, {
              buffer = term.bufnr,
              desc = "Close terminal panel",
            })
          end,
        })

        vim.keymap.set("n", "<leader>tt", toggle_ide_terminal, {
          desc = "Toggle terminal panel",
          silent = true,
        })

        local function send_to_ide_terminal(cmd)
          if not ide_terminal:is_open() then
            ide_terminal:open(terminal_size, "horizontal")
          else
            ide_terminal:focus()
          end
          ide_terminal:send(cmd)
        end

        local build_qf_id
        local build_qf_context
        local build_qf_items
        local build_previous_qf_id
        local build_trouble_view
        local build_qf_winid

        local function build_quickfix_window(winid)
          if not winid or not vim.api.nvim_win_is_valid(winid) then
            return nil
          end

          local window = vim.fn.getwininfo(winid)[1]
          if window and window.quickfix == 1 and window.loclist == 0 then
            return window
          end
        end

        local function open_build_quickfix()
          local existing_windows = {}
          for _, window in ipairs(vim.fn.getwininfo()) do
            existing_windows[window.winid] = true
          end

          vim.cmd("botright copen 8")

          for _, window in ipairs(vim.fn.getwininfo()) do
            if not existing_windows[window.winid]
              and window.quickfix == 1
              and window.loclist == 0 then
              build_qf_winid = window.winid
              return
            end
          end
        end

        local function select_quickfix_list(id)
          local target = vim.fn.getqflist({ id = id, nr = 0 })
          if target.id ~= id or not target.nr or target.nr == 0 then
            return false
          end

          local current = vim.fn.getqflist({ id = 0, nr = 0 })
          local distance = target.nr - current.nr
          if distance > 0 then
            pcall(vim.cmd, "silent cnewer " .. distance)
          elseif distance < 0 then
            pcall(vim.cmd, "silent colder " .. -distance)
          end
          return vim.fn.getqflist({ id = 0 }).id == id
        end

        local function restore_previous_quickfix_list()
          if not build_previous_qf_id or build_previous_qf_id == 0 then
            return
          end

          local current = vim.fn.getqflist({ id = 0, nr = 0 })
          if current.id ~= build_qf_id then
            return
          end

          local previous = vim.fn.getqflist({ id = build_previous_qf_id, nr = 0 })
          if previous.id ~= build_previous_qf_id or not previous.nr or previous.nr == 0 then
            return
          end

          local distance = previous.nr - current.nr
          if distance > 0 then
            pcall(vim.cmd, "silent cnewer " .. distance)
          elseif distance < 0 then
            pcall(vim.cmd, "silent colder " .. -distance)
          end
        end

        local function release_build_diagnostics()
          if not build_qf_id then
            return
          end

          local ok_list, current = pcall(vim.fn.getqflist, {
            id = build_qf_id,
            items = 1,
            context = 1,
          })
          local owned = ok_list
            and current.id == build_qf_id
            and current.context == build_qf_context
            and vim.deep_equal(current.items, build_qf_items)

          if owned then
            if build_trouble_view then
              pcall(function()
                if build_trouble_view.opts.mode == "qflist" and build_trouble_view:is_open() then
                  build_trouble_view:close()
                end
              end)
            end

            if build_quickfix_window(build_qf_winid) then
              pcall(vim.api.nvim_win_close, build_qf_winid, true)
            end

            pcall(vim.fn.setqflist, {}, "r", {
              id = build_qf_id,
              title = "Build: clean",
              items = {},
              context = build_qf_context,
            })
            build_qf_items = vim.fn.getqflist({ id = build_qf_id, items = 1 }).items
            restore_previous_quickfix_list()
          else
            build_qf_id = nil
            build_qf_context = nil
            build_qf_items = nil
            build_previous_qf_id = nil
          end

          build_trouble_view = nil
          build_qf_winid = nil
        end

        local function show_build_diagnostics(title, lines)
          release_build_diagnostics()
          local current_qf = vim.fn.getqflist({ id = 0, nr = 0 })
          if build_qf_id then
            if current_qf.id ~= build_qf_id then
              build_previous_qf_id = current_qf.id
            end
            vim.fn.setqflist({}, "r", {
              id = build_qf_id,
              title = title,
              lines = lines,
              context = build_qf_context,
            })
            build_qf_items = vim.fn.getqflist({ id = build_qf_id, items = 1 }).items
          else
            build_previous_qf_id = current_qf.id
            build_qf_context = "nixvim-build-diagnostics:" .. tostring(vim.uv.hrtime())
            vim.fn.setqflist({}, " ", {
              nr = "$",
              title = title,
              lines = lines,
              context = build_qf_context,
            })
            current_qf = vim.fn.getqflist({ id = 0, items = 1 })
            build_qf_id = current_qf.id
            build_qf_items = current_qf.items
          end

          select_quickfix_list(build_qf_id)

          local ok_trouble, trouble = pcall(require, "trouble")
          if ok_trouble then
            local ok_open, view = pcall(function()
              return trouble.open({ mode = "qflist", new = true })
            end)
            if ok_open and view and #build_qf_items > 0 then
              build_trouble_view = view
            else
              open_build_quickfix()
            end
          else
            open_build_quickfix()
          end
        end

        local function clear_build_diagnostics()
          release_build_diagnostics()
        end

        local function watch_cargo_run(output_path, status_path, timeout_path, project_root)
          local uv = vim.uv or vim.loop
          local timer = uv.new_timer()
          local deadline = uv.now() + 10 * 60 * 1000
          local finished = false

          local function cleanup(mark_timeout)
            if finished then
              return false
            end
            finished = true
            if not timer:is_closing() then
              timer:stop()
              timer:close()
            end
            if mark_timeout then
              pcall(vim.fn.writefile, { "" }, timeout_path)
            end
            pcall(vim.fn.delete, output_path)
            pcall(vim.fn.delete, status_path)
            if not mark_timeout then
              pcall(vim.fn.delete, timeout_path)
            end
            return true
          end

          timer:start(250, 250, vim.schedule_wrap(function()
            local status_stat = uv.fs_stat(status_path)
            if not status_stat or status_stat.size == 0 then
              if uv.now() >= deadline and cleanup(true) then
                vim.notify("Cargo run status timed out; stopped build diagnostic watcher", vim.log.levels.WARN)
              end
              return
            end

            local ok_status, status_lines = pcall(vim.fn.readfile, status_path)
            local ok_output, output = pcall(vim.fn.readfile, output_path)
            if not cleanup(false) then
              return
            end
            local status = ok_status and tonumber(table.concat(status_lines, ""))
            output = ok_output and output or {}

            local cargo_started_program = false
            for _, line in ipairs(output) do
              if line:match("^Running `.*`$") then
                cargo_started_program = true
                break
              end
            end

            if status and status ~= 0 and not cargo_started_program then
              show_build_diagnostics(
                "Build: Cargo (" .. vim.fn.fnamemodify(project_root, ":t") .. ")",
                output
              )
              vim.notify("Cargo build failed", vim.log.levels.ERROR)
            else
              clear_build_diagnostics()
            end
          end))
        end

        local function run_current_file()
          local file = vim.fn.expand("%:p")
          if file == "" or vim.bo.buftype ~= "" then
            vim.notify("Open a saved source file first", vim.log.levels.WARN)
            return
          end

          if vim.bo.modified then
            vim.notify("Save the file before running it", vim.log.levels.WARN)
            return
          end

          local filetype = vim.bo.filetype
          local directory = vim.fn.fnamemodify(file, ":h")
          local filename = vim.fn.fnamemodify(file, ":t")

          if filetype == "c" or filetype == "cpp" then
            local compiler = filetype == "c" and "clang" or "clang++"
            local executable = vim.fn.tempname()
            vim.notify("Compiling " .. filename .. "...", vim.log.levels.INFO)

            vim.system(
              { compiler, file, "-o", executable },
              { cwd = directory, text = true },
              vim.schedule_wrap(function(obj)
                if obj.code ~= 0 then
                  local raw_output = (obj.stderr or "") .. "\n" .. (obj.stdout or "")
                  local lines = vim.split(raw_output, "\n", { trimempty = true })
                  show_build_diagnostics("Build: " .. filename, lines)
                  vim.notify("Compilation failed for " .. filename, vim.log.levels.ERROR)
                  pcall(vim.fn.delete, executable)
                else
                  clear_build_diagnostics()
                  local run_cmd = "cd " .. vim.fn.shellescape(directory) .. " && "
                    .. vim.fn.shellescape(executable) .. "; rm -f " .. vim.fn.shellescape(executable)
                  send_to_ide_terminal(run_cmd)
                end
              end)
            )
          elseif filetype == "rust" then
            local manifest = vim.fs.find("Cargo.toml", { path = directory, upward = true })[1]
            if manifest then
              local project_root = vim.fn.fnamemodify(manifest, ":h")
              local metadata = vim.system({ "cargo", "metadata", "--no-deps", "--format-version", "1", "--manifest-path", manifest }, { cwd = project_root, text = true }):wait()
              if metadata.code ~= 0 then
                vim.notify("Cargo metadata failed: " .. vim.fn.trim(metadata.stderr or ""), vim.log.levels.ERROR)
                return
              end
              local ok_metadata, cargo = pcall(vim.json.decode, metadata.stdout)
              if not ok_metadata then
                vim.notify("Could not read Cargo project metadata: " .. tostring(cargo), vim.log.levels.ERROR)
                return
              end
              local binaries = {}
              for _, package in ipairs(cargo.packages or {}) do
                for _, target in ipairs(package.targets or {}) do
                  if vim.tbl_contains(target.kind or {}, "bin") then
                    table.insert(binaries, { package = package, target = target })
                  end
                end
              end
              local current_file = vim.uv.fs_realpath(file) or file
              local selected
              for _, binary in ipairs(binaries) do
                local source = vim.uv.fs_realpath(binary.target.src_path) or binary.target.src_path
                if source == current_file then selected = binary; break end
              end
              if not selected and #binaries == 1 then selected = binaries[1]
              elseif not selected and #binaries > 1 then
                local choices = { "Select Cargo binary:" }
                for _, binary in ipairs(binaries) do table.insert(choices, binary.package.name .. "/" .. binary.target.name) end
                selected = binaries[vim.fn.inputlist(choices)]
              end
              if not selected then
                vim.notify("No Cargo binary selected", vim.log.levels.WARN)
                return
              end
              local output_path = vim.fn.tempname()
              local status_path = vim.fn.tempname()
              local timeout_path = vim.fn.tempname()
              local run_script = "cargo run --message-format=short --manifest-path " .. vim.fn.shellescape(selected.package.manifest_path)
                .. " --bin " .. vim.fn.shellescape(selected.target.name) .. " 2> >(tee "
                .. vim.fn.shellescape(output_path)
                .. " >&2); status=$?; wait; printf '%s' \"$status\" > "
                .. vim.fn.shellescape(status_path)
                .. "; if test -e " .. vim.fn.shellescape(timeout_path) .. "; then rm -f "
                .. vim.fn.shellescape(output_path) .. " "
                .. vim.fn.shellescape(status_path) .. " "
                .. vim.fn.shellescape(timeout_path) .. "; fi"
                .. "; exit \"$status\""
              local run_cmd = "cd " .. vim.fn.shellescape(project_root)
                .. " && bash -o pipefail -c " .. vim.fn.shellescape(run_script)
              watch_cargo_run(output_path, status_path, timeout_path, project_root)
              send_to_ide_terminal(run_cmd)
            else
              local executable = vim.fn.tempname()
              vim.notify("Compiling " .. filename .. "...", vim.log.levels.INFO)
              vim.system(
                { "rustc", "--edition=2021", "--error-format=short", file, "-o", executable },
                { cwd = directory, text = true },
                vim.schedule_wrap(function(obj)
                  if obj.code ~= 0 then
                    local raw_output = (obj.stderr or "") .. "\n" .. (obj.stdout or "")
                    local lines = vim.split(raw_output, "\n", { trimempty = true })
                    show_build_diagnostics("Build: " .. filename, lines)
                    vim.notify("rustc compilation failed for " .. filename, vim.log.levels.ERROR)
                    pcall(vim.fn.delete, executable)
                  else
                    clear_build_diagnostics()
                    local run_cmd = "cd " .. vim.fn.shellescape(directory) .. " && "
                      .. vim.fn.shellescape(executable) .. "; rm -f " .. vim.fn.shellescape(executable)
                    send_to_ide_terminal(run_cmd)
                  end
                end)
              )
            end
          elseif filetype == "lua" then
            clear_build_diagnostics()
            local run_cmd = "cd " .. vim.fn.shellescape(directory) .. " && lua " .. vim.fn.shellescape(file)
            send_to_ide_terminal(run_cmd)
          else
            vim.notify("No run command configured for filetype: " .. filetype, vim.log.levels.WARN)
          end
        end

        vim.api.nvim_create_user_command("RunCurrentFile", run_current_file, {})
        vim.keymap.set("n", "<leader>rr", run_current_file, {
          desc = "Run current source file",
          silent = true,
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

        -- Keep terminal transparency while preserving each theme's foregrounds and styles.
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
          desc = "Keep terminal background transparent across colorschemes",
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
