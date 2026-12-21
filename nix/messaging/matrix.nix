{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.matrix;
in {
  options.matrix = {
    enable = lib.mkEnableOption "matrix";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [pkgs.sable-next];
  };
}
