{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.userSettings.nixvim.enable {
    # Debugger and debugger UI.
    programs.nixvim.plugins = {
      dap =
        let
          launchConfiguration = {
            type = "codelldb";
            request = "launch";
            name = "Launch executable";
            program.__raw = ''
              function()
                local dap = require("dap")
                if vim.bo.modified then
                  vim.notify("Save the file before debugging it", vim.log.levels.WARN)
                  return dap.ABORT
                end

                local selected = vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
                if selected == "" then
                  return dap.ABORT
                end

                local executable = vim.fn.fnamemodify(vim.fn.expand(vim.fn.trim(selected)), ":p")
                if vim.fn.executable(executable) ~= 1 then
                  vim.notify("Not an executable file: " .. executable, vim.log.levels.ERROR)
                  return dap.ABORT
                end

                return executable
              end
            '';
            cwd = "\${workspaceFolder}";
            args = [ ];
            stopOnEntry = false;
          };
        in
        {
          enable = true;
          adapters.servers.codelldb = {
            port = "\${port}";
            executable = {
              command = "${pkgs.vscode-extensions.vadimcn.vscode-lldb.adapter}/bin/codelldb";
              args = [
                "--port"
                "\${port}"
              ];
            };
          };
          configurations = {
            c = [ launchConfiguration ];
            cpp = [ launchConfiguration ];
            rust = [ launchConfiguration ];
          };
        };

      dap-ui = {
        enable = true;
        settings.layouts = [
          {
            elements = [
              {
                id = "scopes";
                size = 0.75;
              }
              {
                id = "watches";
                size = 0.25;
              }
            ];
            size = 40;
            position = "right";
          }
        ];
      };
    };
  };
}
