{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.ntfy;
in {
  options.ntfy = {
    enable = lib.mkEnableOption "ntfy";
    topics = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "List of topic URLs to subscribe to";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [pkgs.ntfy-sh];

    systemd.user.services = let
      ntfy = lib.getExe pkgs.ntfy-sh;
      notify-send = lib.getExe pkgs.libnotify;
    in
      lib.pipe cfg.topics [
        (map (topic: let
          topic-name = lib.last (lib.split "/" topic);
        in {
          name = "ntfy-notify-send-${topic-name}";
          value = {
            Install.WantedBy = ["graphical-session.target"];
            Unit.Description = "Subscribe to ntfy topic ${topic} and send as desktop notification";
            Service = {
              Type = "simple";
              ExecStart = ''
                ${ntfy} subscribe --debug ${topic} '${notify-send} --app-name="${topic-name} [ntfy]" "$t" "$m"'
              '';
            };
          };
        }))
        lib.listToAttrs
      ];
  };
}
