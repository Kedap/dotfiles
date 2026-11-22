{...}: {
  globals.mapleader = " ";

  opts = {
    # Apariencia y UI
    number = true;
    relativenumber = true;
    termguicolors = true;
    cursorline = true;
    colorcolumn = "105"; # Los valores de string se mantienen como strings
    signcolumn = "auto:5";
    conceallevel = 2;
    scrolloff = 8; # deja líneas de contexto arriba/abajo del cursor
    splitright = true; # :vsplit abre a la derecha
    splitbelow = true; # :split abre abajo

    # Comportamiento del texto y la indentación
    fileencoding = "utf-8";
    expandtab = true;
    tabstop = 2;
    shiftwidth = 2;
    smartindent = true;
    wrap = false;

    # Búsqueda
    incsearch = true;
    ignorecase = true;
    smartcase = true; # distingue mayúsculas si la búsqueda las tiene

    # Persistencia y respuesta
    undofile = true; # el historial de undo sobrevive al cerrar el archivo
    updatetime = 250; # CursorHold, gitsigns y diagnósticos más rápidos

    # Misceláneos
    mouse = "a";
    errorbells = false;
    clipboard = "unnamedplus";
    showmatch = true;
    backup = false;
    spelllang = "es";
  };

  highlight = {
    ColorColumn = {
      bg = "lightgrey";
      ctermbg = "Black";
    };
  };

  autoCmd = [
    {
      event = "TextYankPost";
      pattern = "*";
      command = ''lua vim.hl.on_yank{higroup="IncSearch", timeout=700}'';
    }
    {
      event = "FileType";
      pattern = "json";
      command = "setlocal formatexpr= | setlocal formatprg=jq";
    }
  ];
}
