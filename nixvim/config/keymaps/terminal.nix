# -- Grupo Terminal --
{...}: {
  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>t";
      group = "Terminal";
    }
    {
      __unkeyed-1 = "<leader>tb";
      __unkeyed-2 = "<cmd>tab DBUI<CR>";
      desc = "Conectarte con la base de datos...";
    }
    {
      __unkeyed-1 = "<leader>tf";
      __unkeyed-2 = "<cmd>ToggleTerm direction=float<CR>";
      desc = "Terminal flotante";
    }
    {
      __unkeyed-1 = "<leader>tg";
      __unkeyed-2 = "<cmd>tabnew<CR><cmd>term<CR>";
      desc = "Una terminal simple en una tab nueva";
    }
    {
      __unkeyed-1 = "<leader>ts";
      __unkeyed-2 = "<cmd>split<CR><cmd>term<CR>";
      desc = "Una terminal AUN MAS SIMPLE";
    }
    {
      __unkeyed-1 = "<leader>tt";
      __unkeyed-2 = "<cmd>ToggleTerm<CR>";
      desc = "Una terminal simple";
    }
  ];
}
