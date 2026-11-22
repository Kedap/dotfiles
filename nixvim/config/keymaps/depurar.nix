# -- Grupo Depurar --
{...}: {
  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>d";
      group = "Depurar";
      icon = {
        icon = "󰃤 ";
        color = "red";
      };
    }
    {
      __unkeyed-1 = "<leader>dC";
      __unkeyed-2 = "<cmd>DapTerminate<CR>";
      desc = "Quitar el depurador";
    }
    {
      __unkeyed-1 = "<leader>dP";
      __unkeyed-2 = "<cmd>lua require'dap'.step_over()<CR>";
      desc = "Step over";
    }
    {
      __unkeyed-1 = "<leader>db";
      __unkeyed-2 = "<cmd>lua require'dap'.toggle_breakpoint()<CR>";
      desc = "Poner/quitar breakpoint";
    }
    {
      __unkeyed-1 = "<leader>dc";
      __unkeyed-2 = "<cmd>lua require'dap'.continue()<CR>";
      desc = "Continuar con la depuración";
    }
    {
      __unkeyed-1 = "<leader>de";
      __unkeyed-2 = "<cmd>lua require'telescope'.extensions.dap.list_breakpoints{}<CR>";
      desc = "Ver los breakpoints";
    }
    {
      __unkeyed-1 = "<leader>dk";
      __unkeyed-2 = "<cmd>lua require'dap'.set_breakpoint(vim.fn.input('Breakpoint condition: '))<CR>";
      desc = "Poner un breakpoint condicional";
    }
    {
      __unkeyed-1 = "<leader>dl";
      __unkeyed-2 = "<cmd>lua require'dap'.clear_breakpoints()<CR>";
      desc = "Limpiar los breakpoint";
    }
    {
      __unkeyed-1 = "<leader>dp";
      __unkeyed-2 = "<cmd>lua require'dap'.step_into()<CR>";
      desc = "Step into";
    }
  ];
}
