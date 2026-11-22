{...}: {
  imports = [
    ./core.nix
    ./buffer.nix
    ./codigo.nix
    ./depurar.nix
    ./archivos.nix
    ./git.nix
    ./colores.nix
    ./encontrar.nix
    ./lenguajes.nix
    ./terminal.nix
    ./tabs.nix
    ./http.nix
  ];

  opts = {
    timeout = true;
    timeoutlen = 300;
  };

  plugins = {
    which-key = {
      enable = true;
      settings = {
        icons = {
          breadcrumb = "»";
          color = true;
          ellipsis = "…";
          group = "";
          mappings = true;
          separator = "󰅂";
          keys = {
            BS = "󰁮";
            C = "󰘴 ";
            CR = "󰌑 ";
            D = "󰘳 ";
            Down = " ";
            Esc = "󱊷 ";
            F1 = "󱊫";
            F10 = "󱊴";
            F11 = "󱊵";
            F12 = "󱊶";
            F2 = "󱊬";
            F3 = "󱊭";
            F4 = "󱊮";
            F5 = "󱊯";
            F6 = "󱊰";
            F7 = "󱊱";
            F8 = "󱊲";
            F9 = "󱊳";
            Left = " ";
            M = "󰘵 ";
            NL = "󰌑 ";
            Right = " ";
            S = "󰘶 ";
            ScrollWheelDown = "󱕐 ";
            ScrollWheelUp = "󱕑 ";
            Space = "󱁐 ";
            Tab = "󰌒 ";
            Up = " ";
          };
        };
        spelling = {
          enabled = true;
          suggestions = 20;
        };
      };
    };
    tmux-navigator.enable = true;
  };

  keymaps = [
    {
      mode = "v";
      key = "<";
      action = "<gv";
    }
    {
      mode = "v";
      key = ">";
      action = ">gv";
    }
    {
      mode = "n";
      key = "\\";
      action = ":noh<cr>";
    }
    {
      mode = "n";
      key = "gd";
      action = "<cmd>lua vim.lsp.buf.definition()<CR>";
    }
    {
      mode = "n";
      key = "K";
      action = "<cmd>Lspsaga hover_doc<cr>";
      options.silent = true;
    }
    {
      mode = "n";
      key = "gn";
      action = "<cmd>Lspsaga diagnostic_jump_next<cr>";
    }
    {
      mode = "n";
      key = "gp";
      action = "<cmd>Lspsaga diagnostic_jump_prev<cr>";
    }
    {
      mode = "n";
      key = "<F5>";
      action = "<cmd>lua require'dap'.continue()<CR>";
    }
    {
      mode = "t";
      key = "<C-x>";
      action = "<C-\\><C-N>";
    }
  ];
}
