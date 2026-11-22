# -- Core --
{...}: {
  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>q";
      __unkeyed-2 = "<cmd>confirm q<cr>";
      desc = "Salir";
      icon = {
        icon = "󰈆 ";
        color = "red";
      };
    }
    {
      __unkeyed-1 = "<leader>r";
      __unkeyed-2 = "o<Esc>";
      desc = "Agregar linea nueva";
      icon = {
        icon = " ";
        color = "green";
      };
    }
    {
      __unkeyed-1 = "<leader>R";
      __unkeyed-2 = "i<CR><Esc>";
      desc = "Agregar linea nueva donde estes";
      icon = {
        icon = " ";
        color = "red";
      };
    }
  ];
}
