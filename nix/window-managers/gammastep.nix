{
  lib,
  config,
  ...
}: let
  cfg = config.gammastep;
in {
  options.gammastep = {
    enable = lib.mkEnableOption "gammastep";
    fedoraGeoclueAgent = lib.mkEnableOption "a Geoclue demo agent for the geoclue2 provider (needed on Fedora; NixOS provides its own)";
  };

  config = lib.mkIf cfg.enable {
    services.gammastep = {
      enable = true;
      tray = true;
      provider = "geoclue2";
      temperature = {
        day = 6500;
        night = 4300;
      };
      settings = {
        general = {
          gamma-night = 0.9;
        };
      };
    };

    systemd.user.services.geoclue-agent = lib.mkIf cfg.fedoraGeoclueAgent {
      Unit = {
        Description = "Geoclue location agent";
        PartOf = ["graphical-session.target"];
        Before = ["gammastep.service"];
      };
      Install.WantedBy = ["graphical-session.target"];
      Service = {
        ExecStart = "/usr/libexec/geoclue-2.0/demos/agent";
        Restart = "on-failure";
      };
    };
  };
}
