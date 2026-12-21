{
  inputs,
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.noctalia;
in {
  options.noctalia = {
    enable = lib.mkEnableOption "noctalia";
    noctaliaExe = lib.mkOption {
      type = lib.types.str;
      internal = true;
      readOnly = true;
      default =
        if config.programs.noctalia.package != null
        then lib.getExe config.programs.noctalia.package
        else "noctalia";
      description = "Executable for noctalia, depending on nix or system install";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.grim # for plugin: fel/ocr
      pkgs.slurp # for plugin: fel/ocr
      pkgs.tesseract # for plugin: fel/ocr
    ];
    programs = {
      nix-search-tv = {
        # for plugin: knyrps/nix-search
        enable = true;
        settings = {
          indexes = ["nixpkgs" "nixos" "home-manager" "noogle"];
        };
      };
    };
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
            "screenshot"
            "group:g1"
            "group:plugins"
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
            {
              enabled = true;
              id = "plugins";
              # accordion  = true;
              members = [
                "fel/ocr:ocr"
                "0rgl/localsend-plus:widget"
                "alok-debnath/shelf:shelf"
                "nightwatch75/topgrade-wrapper:topgrade-wrapper"
              ];
            }
          ];
        };
        #  }}}1

        plugins = {
          enabled = [
            "0rgl/localsend-plus"
            "alok-debnath/shelf"
            "fel/ocr"
            "kjvdven/case-convert"
            "knyrps/nix-search"
            "mellotanica/launcher-pass"
            "nightwatch75/topgrade-wrapper"
            "noctalia/kaomoji"
            "noctalia/translator"
            "weinguyen/shell-command"
            # "mgeldi/pixel-shift"
            # "zhangdm/als-brightness"
          ];
          #  {{{
          source = [
            {
              name = "official";
              kind = "path";
              location = "${inputs.noctalia-plugins-official}";
              enabled = true;
            }
            {
              name = "community";
              kind = "path";
              location = "${inputs.noctalia-plugins-community}";
              enabled = true;
            }
          ];
          #  }}}
        };

        dock = {
          auto_hide = true;
          enabled = true;
          reserve_space = false;
        };

        lockscreen.enabled = true;
        wallpaper = {
          edge_smoothness = 0;
          transition_duration = 5000;
          automation = {
            enabled = true;
            recursive = true;
          };
        };

        audio = {
          enable_overdrive = true;
          enable_notification_sounds = false;
        };
        brightness = {
          enable_ddcutil = true;
          minimum_brightness = 0.1;
        };

        widget = {
          date.vertical_format = ''{:d%\n%m}'';
          network.show_label = false;
          tray.drawer = true;
          spacer_2.length = 15;
          volume.show_label = false;
          # workspaces.capsule = true;
        };
        shell = {
          launcher = {
            layout = "simple";
            category_icons_only = true;
          };
          password_style = "random";
          polkit_agent = true;
          screenshot = {
            annotate = true;
            save_to_file = false;
          };
        };
        storage = {
          key_source = "file";
          key_file = config.age.secrets.noctalia-master-key.path;
        };
      };
    };
    age.secrets.noctalia-master-key.file = ../../secrets/noctalia-encrypted-storage-master-key.age;
  };
}
# vim: fdm=marker
