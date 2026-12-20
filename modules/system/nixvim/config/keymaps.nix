{
  config,
  lib,
  ...
}:
{
  config = lib.mkIf config.userSettings.nixvim.enable {
    programs.nixvim.keymaps = [
      {
        mode = "n";
        key = "z";
        action = "<Nop>";
        options.desc = "Disable built-in z commands";
      }
      {
        mode = "i";
        key = "<C-l>";
        action = "<cmd>lua require(\"luasnip\").jump(1)<CR>";
        options.desc = "Next snippet placeholder";
      }
      {
        mode = "i";
        key = "<C-h>";
        action = "<cmd>lua require(\"luasnip\").jump(-1)<CR>";
        options.desc = "Previous snippet placeholder";
      }
      {
        mode = "n";
        key = "gd";
        action = "<cmd>lua vim.lsp.buf.definition()<CR>";
        options.desc = "Go to definition";
      }
      {
        mode = "n";
        key = "gr";
        action = "<cmd>lua vim.lsp.buf.references()<CR>";
        options.desc = "Find references";
      }
      {
        mode = "n";
        key = "K";
        action = "<cmd>lua vim.lsp.buf.hover()<CR>";
        options.desc = "Hover documentation";
      }
      {
        mode = "n";
        key = "<leader>rn";
        action = "<cmd>lua vim.lsp.buf.rename()<CR>";
        options.desc = "Rename symbol";
      }
      {
        mode = "n";
        key = "<leader>ca";
        action = "<cmd>lua vim.lsp.buf.code_action()<CR>";
        options.desc = "Code action";
      }
      {
        mode = "n";
        key = "<leader>e";
        action = "<cmd>lua vim.diagnostic.open_float()<CR>";
        options.desc = "Show diagnostic";
      }
      {
        mode = "n";
        key = "<leader>co";
        action = "<cmd>botright copen 8<CR>";
        options.desc = "Open quickfix list";
      }
      {
        mode = "n";
        key = "<leader>ff";
        action = "<cmd>lua Snacks.picker.files()<CR>";
        options.desc = "Find files";
      }
      {
        mode = "n";
        key = "<leader>fg";
        action = "<cmd>lua Snacks.picker.grep()<CR>";
        options.desc = "Live grep";
      }
      {
        mode = "n";
        key = "<Esc>";
        action = "<cmd>nohlsearch<CR><Esc>";
        options.desc = "Clear search";
      }
    ];
  };
}
