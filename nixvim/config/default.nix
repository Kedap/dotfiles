{
  pkgs,
  lib,
  ...
}: {
  imports = [
    ./options.nix
    ./keymaps
    ./plugins/main.nix
  ];

  # Arranque más rápido: Lua precompilado a bytecode y caché del loader
  performance.byteCompileLua = {
    enable = true;
    nvimRuntime = true;
    configs = true;
    plugins = true;
  };
  luaLoader.enable = true;

  extraPackages = with pkgs; [
    ripgrep
    fd
    trash-cli
    jq
  ];

  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "codeium"
      "cmp-spell"
      "cmp-emoji"
      "cmp-calc"
      "git-conflict.nvim"
      "tree-sitter-http"
    ];
}
