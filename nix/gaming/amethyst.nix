{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.amethyst;
in {
  options.amethyst = {
    enable = lib.mkEnableOption "amethyst";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [pkgs.amethyst-mod-manager];
  };
}
