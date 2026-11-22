# -- Grupo Http --
{...}: {
  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>h";
      group = "Http (API rest)";
      icon = {
        icon = " ";
        color = "blue";
      };
    }
    {
      __unkeyed-1 = "<leader>hr";
      __unkeyed-2 = "<cmd>Rest run<CR>";
      desc = "Hacer petición del documento";
    }
    {
      __unkeyed-1 = "<leader>hR";
      __unkeyed-2 = "<cmd>Rest last<CR>";
      desc = "Volver a ejecutar la petición";
    }
    {
      __unkeyed-1 = "<leader>ho";
      __unkeyed-2 = "<cmd>Rest open<CR>";
      desc = "Abrir el panel de resultados";
    }
  ];
}
