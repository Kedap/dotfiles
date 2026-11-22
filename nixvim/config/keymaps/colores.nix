# -- Grupo Colores --
{...}: {
  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>k";
      group = "Colores";
      icon = {
        icon = " ";
        color = "yellow";
      };
    }
    {
      __unkeyed-1 = "<leader>ka";
      __unkeyed-2 = ":Shades<CR>";
      desc = "Seleccionar color";
    }
    {
      __unkeyed-1 = "<leader>kh";
      __unkeyed-2 = ":Huefy<CR>";
      desc = "Seleccionar color hue";
    }
  ];
}
