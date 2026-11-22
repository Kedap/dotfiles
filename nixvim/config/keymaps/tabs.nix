# -- Grupo Tabs --
{...}: {
  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>w";
      group = "Tabs";
    }
    {
      __unkeyed-1 = "<leader>wC";
      __unkeyed-2 = "<cmd>bd<CR>";
      desc = "Borrar buffer actual";
    }
    {
      __unkeyed-1 = "<leader>wN";
      __unkeyed-2 = "<cmd>tabnew<CR>";
      desc = "Nuevo tab";
    }
    {
      __unkeyed-1 = "<leader>wc";
      __unkeyed-2 = "<cmd>tabclose<CR>";
      desc = "Quitar tab";
    }
    {
      __unkeyed-1 = "<leader>wl";
      __unkeyed-2 = "<cmd>tabs<CR>";
      desc = "Lista de tabs";
    }
    {
      __unkeyed-1 = "<leader>wn";
      __unkeyed-2 = "<cmd>tabn<CR>";
      desc = "Siguiente tab";
    }
    {
      __unkeyed-1 = "<leader>wp";
      __unkeyed-2 = "<cmd>tabp<CR>";
      desc = "Anterior tab";
    }
    {
      __unkeyed-1 = "<leader>ws";
      __unkeyed-2 = "<cmd>split<CR>";
      desc = "Split de arriba y abajo";
    }
    {
      __unkeyed-1 = "<leader>wv";
      __unkeyed-2 = "<cmd>vsplit<CR>";
      desc = "Split de derecha a izquierda";
    }
  ];
}
