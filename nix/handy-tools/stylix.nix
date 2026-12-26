{
  pkgs,
  lib,
  config,
  inputs,
  ...
}: let
  cfg = config.sx;
  nightfox-nvim = pkgs.fetchFromGitHub {
    owner = "EdenEast";
    repo = "nightfox.nvim";
    rev = "4dacd3f0185a2227bdf3b6c0975a8f0bf87cac9a";
    hash = "sha256-LR0VqMMuH3GN6uI2aun7yOFsLxhGASMnFuzMrhPNJ+Q=";
  };
in {
  imports = [inputs.stylix.homeModules.stylix];
  options.sx = {
    enable = lib.mkEnableOption "sx";
    base16Scheme = lib.mkOption {
      type = lib.types.path;
      default = "${nightfox-nvim}/extra/duskfox/base16.yaml";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.vivid.enable = true;
    stylix = {
      enable = true;
      inherit (cfg) base16Scheme;
      fonts = {
        monospace = {
          package = pkgs.maple-mono.NF;
          name = "Maple Mono NF";
        };
        sansSerif = {
          package = pkgs.carlito;
          name = "Carlito";
        };
        serif = {
          # TODO: Find better font
          package = pkgs.carlito;
          name = "Carlito";
        };
      };
      targets = {
        neovim.enable = false;
        firefox.enable = false;
        floorp.profileNames = ["default"];
      };
    };
  };
}
