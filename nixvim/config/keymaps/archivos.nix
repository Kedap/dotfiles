# -- Grupo Archivos --
{...}: {
  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>f";
      group = "Archivos";
      icon = {
        icon = "󰈔";
        color = "cyan";
      };
    }
    {
      __unkeyed-1 = "<leader>fc";
      __unkeyed-2 = "<cmd>UndotreeToggle<CR>";
      desc = "Ver arbol de cambios";
    }
    {
      __unkeyed-1 = "<leader>fd";
      __unkeyed-2 = "<cmd>e ~/.config/nvim<CR>";
      desc = "Editar dotfiles de NeoGOD";
    }
    {
      __unkeyed-1 = "<leader>ff";
      __unkeyed-2 = "<cmd>Telescope find_files<CR>";
      desc = "Encontrar archivos";
    }
    {
      __unkeyed-1 = "<leader>fF";
      __unkeyed-2 = "<cmd>Telescope find_files follow=true no_ignore=true hidden=true<CR>";
      desc = "Encontrar archivos";
    }
    {
      __unkeyed-1 = "<leader>fL";
      __unkeyed-2 = "<cmd>Telescope oldfiles<CR>";
      desc = "Abiertos recientemente";
    }
    {
      __unkeyed-1 = "<leader>fm";
      __unkeyed-2 = "<cmd>Telescope marks<CR>";
      desc = "Buscar en marcas";
    }
    {
      __unkeyed-1 = "<leader>fk";
      __unkeyed-2 = "<cmd>lua require('nvim-silicon').shoot()<CR>";
      desc = "Tomar captura con silicon";
    }
    {
      __unkeyed-1 = "<leader>fl";
      __unkeyed-2 = "<cmd>Oil<CR>";
      desc = "Oil time!";
    }
    {
      __unkeyed-1 = "<leader>fn";
      __unkeyed-2 = ":NvimTreeToggle<CR>";
      desc = "Abrir gestor de archivos";
    }
    {
      __unkeyed-1 = "<leader>fo";
      __unkeyed-2 = ":w! <cr>";
      desc = "Guardar";
    }
    {
      __unkeyed-1 = "<leader>fs";
      __unkeyed-2 = ":x! <cr>";
      desc = "Guardar y salir";
    }
    {
      __unkeyed-1 = "<leader>fh";
      __unkeyed-2 = "<cmd> lua Snacks.scratch()<cr>";
      desc = "Abrir un archivo de scratch";
    }
    {
      __unkeyed-1 = "<leader>fH";
      __unkeyed-2 = "<cmd> lua Snacks.scratch.select()()<cr>";
      desc = "Seleccionar un archivo de scratch";
    }
    {
      __unkeyed-1 = "<leader>fy";
      __unkeyed-2 = "<cmd>let @+=expand(\"%:.\")<cr>";
      desc = "Copiar la ruta relativa";
    }
    {
      __unkeyed-1 = "<leader>fY";
      __unkeyed-2 = "<cmd>let @+ = expand('%:p')<cr>";
      desc = "Copiar la ruta absoluta";
    }
    {
      __unkeyed-1 = "<leader>fw";
      __unkeyed-2 = "<cmd>set wrap!<cr>";
      desc = "Toggle wrap";
    }
  ];
}
