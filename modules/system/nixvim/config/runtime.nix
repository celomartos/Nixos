{
  config,
  lib,
  ...
}:

{
  config = lib.mkIf config.userSettings.nixvim.enable {
    programs.nixvim.extraConfigLua = ''
      local external_file_changes = vim.api.nvim_create_augroup("external_file_changes", { clear = true })

      vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
        group = external_file_changes,
        desc = "Reload externally changed, unmodified buffers",
        command = "checktime",
      })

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

      -- Keep the editor background transparent.
      local transparent_groups = {
        "Normal", "NormalNC", "NormalFloat", "FloatBorder", "SignColumn",
        "EndOfBuffer", "NormalSB", "MsgArea", "MsgSeparator", "FloatTitle",
        "FloatFooter", "SnacksPicker", "SnacksPickerNormal",
        "SnacksPickerBorder", "SnacksPickerTitle", "SnacksPickerFooter",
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
        desc = "Keep editor background transparent",
        callback = apply_transparency,
      })
      apply_transparency()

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
    '';
  };
}
