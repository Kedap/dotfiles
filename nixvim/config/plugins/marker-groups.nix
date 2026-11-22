{pkgs, ...}: let
  marker-groups-nvim = pkgs.vimUtils.buildVimPlugin {
    pname = "marker-groups-nvim";
    version = "bc2b34a";
    src = pkgs.fetchFromGitHub {
      owner = "jameswolensky";
      repo = "marker-groups.nvim";
      rev = "bc2b34abfc041143fdf423aad64cb8fcf80ef279";
      hash = "sha256-mbOpJ4DSpfs5oZbX1wiOxTN6AYenYzEl2t7276LVTCs=";
    };
    # Descomenta y añade dependencias si el plugin las necesita
    dependencies = [
      pkgs.vimPlugins.snacks-nvim
    ];
  };
in {
  extraPlugins = [
    marker-groups-nvim
  ];

  # Opcional: añade la configuración de Lua aquí
  extraConfigLua = ''
    require('marker-groups').setup({
      picker = 'snacks',
      keymaps = {
        enabled = true,
        prefix = '<leader>fe',
      }
    })
  '';
}
