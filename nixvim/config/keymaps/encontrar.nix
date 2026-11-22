# -- Grupo Encontrar --
{...}: {
  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>l";
      group = "Encontrar";
      icon = {
        icon = " ";
        color = "green";
      };
    }
    {
      __unkeyed-1 = "<leader>la";
      __unkeyed-2 = "<cmd>Telescope live_grep<CR>";
      desc = "Encontrar palabras";
    }
    {
      __unkeyed-1 = "<leader>lw";
      __unkeyed-2 = "<cmd>Telescope grep_string<CR>";
      desc = "Encontrar palabra sobre el cursor";
    }
    {
      __unkeyed-1 = "<leader>ll";
      __unkeyed-2 = "<cmd>HopChar2<CR>";
      desc = "Encontrar palabras en tu vista";
    }
    {
      __unkeyed-1 = "<leader>lt";
      __unkeyed-2 = "<cmd>TodoTelescope<CR>";
      desc = "Encontrar los comentarios";
    }
    {
      __unkeyed-1 = "<leader>lb";
      __unkeyed-2 = "<cmd>Telescope buffers<CR>";
      desc = "Encontrar en los buffers";
    }
  ];
}
