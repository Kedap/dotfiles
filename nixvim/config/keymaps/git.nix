# -- Grupo Git --
{...}: {
  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>g";
      group = "Git";
    }
    {
      __unkeyed-1 = "<leader>gA";
      __unkeyed-2 = "<cmd>Git add --all<CR>";
      desc = "Agregar TODOS los cambios al stage";
    }
    {
      __unkeyed-1 = "<leader>gB";
      __unkeyed-2 = "<cmd>Telescope git_branches<CR>";
      desc = "Rama...";
    }
    {
      __unkeyed-1 = "<leader>gs";
      __unkeyed-2 = "<cmd>Telescope git_status<CR>";
      desc = "Ir a archivos cambiados";
    }
    {
      __unkeyed-1 = "<leader>gD";
      __unkeyed-2 = "<cmd>DiffviewFileHistory %<CR>";
      desc = "Ver TODOS los cambios de ESTE archivo";
    }
    {
      __unkeyed-1 = "<leader>gP";
      __unkeyed-2 = "<cmd>lua require'neogit'.open({'pull'})<CR>";
      desc = "PULL";
    }
    {
      __unkeyed-1 = "<leader>gR";
      __unkeyed-2 = "<cmd>Git restore .<CR>";
      desc = "Restaurar TODOS los ARCHIVOS";
    }
    {
      __unkeyed-1 = "<leader>ga";
      __unkeyed-2 = "<cmd>Git add %<CR>";
      desc = "Agregar este archivo a stage";
    }
    {
      __unkeyed-1 = "<leader>gb";
      __unkeyed-2 = "<cmd>Git blame<CR>";
      desc = "Git blame Bv";
    }
    {
      __unkeyed-1 = "<leader>gc";
      __unkeyed-2 = "<cmd>Neogit commit<CR>";
      desc = "Realizar commit";
    }
    {
      __unkeyed-1 = "<leader>gC";
      __unkeyed-2 = "<cmd>Telescope git_commits<CR>";
      desc = "Checkout a un commit";
    }
    {
      __unkeyed-1 = "<leader>gd";
      __unkeyed-2 = "<cmd>DiffviewOpen<CR>";
      desc = "Ver los ultimos cambios";
    }
    {
      __unkeyed-1 = "<leader>gg";
      __unkeyed-2 = "<cmd>Neogit<CR>";
      desc = "Abrir NeoGit";
    }
    {
      __unkeyed-1 = "<leader>gl";
      __unkeyed-2 = "<cmd>Git log<CR>";
      desc = "Ver commits";
    }
    {
      __unkeyed-1 = "<leader>gp";
      __unkeyed-2 = "<cmd>lua require'neogit'.open({'push'})<CR>";
      desc = "PUSH";
    }
    {
      __unkeyed-1 = "<leader>gq";
      __unkeyed-2 = "<cmd>Git restore --staged %<CR>";
      desc = "Quitar este archivo del stage";
    }
    {
      __unkeyed-1 = "<leader>gr";
      __unkeyed-2 = "<cmd>Git restore %<CR>";
      desc = "Restaurar el archivo";
    }

    # Sub-grupo Hunk
    {
      __unkeyed-1 = "<leader>gh";
      group = "Hunk";
    }
    {
      __unkeyed-1 = "<leader>ghr";
      __unkeyed-2 = "<cmd>Gitsigns reset_hunk<CR>";
      desc = "Restaurar hunk del commit";
    }
    {
      __unkeyed-1 = "<leader>ghs";
      __unkeyed-2 = "<cmd>Gitsigns stage_hunk<CR>";
      desc = "Agrear hunk";
    }
    {
      __unkeyed-1 = "<leader>ghu";
      __unkeyed-2 = "<cmd>Gitsigns undo_stage_hunk<CR>";
      desc = "Quitar hunk del stage";
    }

    # Sub-grupo Conflict
    {
      __unkeyed-1 = "<leader>gk";
      group = "Conflict";
    }
    {
      __unkeyed-1 = "<leader>gkN";
      __unkeyed-2 = "<cmd>GitConflictChooseNone<CR>";
      desc = "Elige NIGÚN cambio";
    }
    {
      __unkeyed-1 = "<leader>gka";
      __unkeyed-2 = "<cmd>GitConflictChooseBoth<CR>";
      desc = "Elige ambos";
    }
    {
      __unkeyed-1 = "<leader>gkl";
      __unkeyed-2 = "<cmd>GitConflictListQf<CR>";
      desc = "Logs de los conflictos";
    }
    {
      __unkeyed-1 = "<leader>gkn";
      __unkeyed-2 = "<cmd>GitConflictNextConflict<CR>";
      desc = "Ir al siguiente cambio";
    }
    {
      __unkeyed-1 = "<leader>gko";
      __unkeyed-2 = "<cmd>GitConflictChooseOurs<CR>";
      desc = "Elige el cambio actual";
    }
    {
      __unkeyed-1 = "<leader>gkO";
      __unkeyed-2 = "<cmd>Git checkout --ours %<CR>";
      desc = "Eligir todos los cambios actuales para este arhcivo";
    }
    {
      __unkeyed-1 = "<leader>gkp";
      __unkeyed-2 = "<cmd>GitConflictPrevConflict<CR>";
      desc = "Ir al anterior cambio";
    }
    {
      __unkeyed-1 = "<leader>gkt";
      __unkeyed-2 = "<cmd>GitConflictChooseTheirs<CR>";
      desc = "Elige el actual entrante";
    }
    {
      __unkeyed-1 = "<leader>gkT";
      __unkeyed-2 = "<cmd>Git checkout --theirs %<CR>";
      desc = "Elegir todos los cambios actuales entrantes";
    }

    # Sub-grupo Stash
    {
      __unkeyed-1 = "<leader>gS";
      group = "Stash";
    }
    {
      __unkeyed-1 = "<leader>gSl";
      __unkeyed-2 = "<cmd>Telescope git_stash<CR>";
      desc = "Ver los Stash";
    }
    {
      __unkeyed-1 = "<leader>gSa";
      __unkeyed-2 = "<cmd>Git stash<CR>";
      desc = "Agrega un stash";
    }
    {
      __unkeyed-1 = "<leader>gSA";
      __unkeyed-2 = "<cmd>Git stash apply<CR>";
      desc = "Aplica el stash";
    }
    {
      __unkeyed-1 = "<leader>gSd";
      __unkeyed-2 = "<cmd>Git stash drop<CR>";
      desc = "Elimina el stash";
    }
    {
      __unkeyed-1 = "<leader>gSp";
      __unkeyed-2 = "<cmd>Git stash pop<CR>";
      desc = "Aplica y elimina el stash";
    }
  ];
}
