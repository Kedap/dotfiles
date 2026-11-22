# -- Grupo Buffer --
{...}: {
  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>b";
      group = "Buffer";
    }
    {
      __unkeyed-1 = "<leader>bc";
      __unkeyed-2 = "<cmd>bd<CR>";
      desc = "Borrar buffer actual";
    }
    {
      __unkeyed-1 = "<leader>bn";
      __unkeyed-2 = "<cmd>BufferLineCycleNext<CR>";
      desc = "Ir al siguiente buffer";
    }
    {
      __unkeyed-1 = "<leader>bp";
      __unkeyed-2 = "<cmd>BufferLineCyclePrev<CR>";
      desc = "Ir al anterior buffer";
    }
    {
      __unkeyed-1 = "<leader>bv";
      __unkeyed-2 = "<cmd>enew<CR>";
      desc = "Abrir un buffer nuevo y vacio";
    }
  ];
}
