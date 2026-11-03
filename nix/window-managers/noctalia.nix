{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.noctalia;
in {
  options.noctalia = {
    enable = lib.mkEnableOption "noctalia";
  };

  config = lib.mkIf cfg.enable {
    programs.noctalia = {
      enable = true;
      package = config.lib.nixGL.wrap pkgs.noctalia;
      settings = {
        #  {{{1
        bar.main = {
          background_opacity = 0.7;
          capsule = true;
          margin_ends = "0%";
          position = "right";
          radius = 10;
          radius_bottom_right = 0;
          radius_top_right = 0;
          shadow = false;

          start = [
            "launcher"
            "clipboard"
            "group:g1"
            "screenshot"
          ];
          center = ["workspaces"];
          end = [
            "tray"
            "group:g2"
            "control-center"
            "session"
          ];

          capsule_group = [
            {
              enabled = true;
              id = "g1";
              members = [
                "clock"
                "spacer_2"
                "date"
              ];
            }
            {
              enabled = true;
              id = "g2";
              members = [
                "network"
                "bluetooth"
                "volume"
                "brightness"
                "battery"
              ];
            }
          ];
        };
        #  }}}1

        dock = {
          auto_hide = true;
          enabled = true;
          reserve_space = false;
        };

        lockscreen.enabled = false;
        wallpaper.enabled = false;

        audio = {
          enable_overdrive = true;
        };
        brightness = {
          enable_ddcutil = true;
          minimum_brightness = 0.1;
        };
        # widget = {
        #   date.vertical_format = "{:%d\\n%m}";
        # };
        shell = {
          launcher.layout = "simple";
          password_style = "random";
          polkit_agent = true;
          screenshot = {
            annotate = true;
            save_to_file = false;
          };
        };
      };
    };
  };
}
# vim: fdm=marker
