# -- Grupo Codigo --
{...}: {
  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>c";
      group = "Codigo";
      icon = {
        icon = "󱀫 ";
        color = "green";
      };
    }
    {
      __unkeyed-1 = "<leader>cD";
      __unkeyed-2 = "<cmd>Lspsaga show_line_diagnostics<CR>";
      desc = "Ver diagnostico";
    }
    {
      __unkeyed-1 = "<leader>ca";
      __unkeyed-2 = "<cmd>Lspsaga code_action<CR>";
      desc = "Accion del codigo";
    }
    {
      __unkeyed-1 = "<leader>cd";
      __unkeyed-2 = "<cmd>Lspsaga peek_definition<CR>";
      desc = "Ver la definición";
    }
    {
      __unkeyed-1 = "<leader>cf";
      __unkeyed-2 = "<cmd>Lspsaga lsp_finder<CR>";
      desc = "Ver referencias";
    }
    {
      __unkeyed-1 = "<leader>ck";
      __unkeyed-2 = "<cmd>lua require('lsp_signature').toggle_float_win()<CR>";
      desc = "Signature brow";
    }
    {
      __unkeyed-1 = "<leader>cl";
      __unkeyed-2 = "<cmd>Trouble diagnostics toggle focus<CR>";
      desc = "Ver logs de LSP";
    }
    {
      __unkeyed-1 = "<leader>cm";
      __unkeyed-2 = "<cmd>Lspsaga outline<CR>";
      desc = "Mapa sobre la referencia";
    }
    {
      __unkeyed-1 = "<leader>cr";
      __unkeyed-2 = "<cmd>Lspsaga rename<CR>";
      desc = "Renombrar...";
    }
    {
      __unkeyed-1 = "<leader>ct";
      __unkeyed-2 = "<cmd>TodoTrouble<CR>";
      desc = "Ver todos los comentarios";
    }
  ];
}
