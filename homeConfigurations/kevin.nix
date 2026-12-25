{
  inputs,
  config,
  pkgs,
  lib,
  git,
  stylix-base16Scheme,
  ...
}:
lib.mkMerge [
  {
    categories.enableAll = true;
    services.ssh-agent.enable = true;
    mpv.withAnime4k = true;
    git = {inherit (git) userName userEmail;};
    jj = {
      inherit (git) userName userEmail;
    };
    mrandr = {
      SCREEN = "eDP-2";
      OUTPUT = "DP-1";
    };
    awww.service = {
      enable = true;
      imagesDir = "/home/kevin/Pictures/Wallpaper";
    };
    sx.base16Scheme = stylix-base16Scheme;
    firefox = {
      withPipewireScreenaudio = true;
      withTridactylNative = true;
    };
    zathura.withLilypondXdgOpen = true;
    hyprland = {
      enable = true;
      monitor = [
        {
          name = "eDP-1";
          scale = 1.6;
        }
        {
          name = "desc:Sony SONY TV  *00 0x01010101";
          # resolution = "1920x1080@60";
          scale = 2;
          extraArgs = {
            vrr = 3;
          };
        }
      ];
    };
    opencode.enable = true;
    claude.enable = true;
    vicinae.enable = true;
    programs.vicinae.systemd.enable = true;
    # Fix for KDE6: https://github.com/LGFae/swww/issues/393
    services.awww.extraArgs = ["--layer" "bottom"];
  }
  {
    ntfy = {
      enable = true;
      topics = map (t: "https://push.kevinbiewesch.com/${t}") [
        "vikunja"
        "mealie"
        "test"
      ];
    };
  }
  {
    stylix.targets.mangohud.fonts.override.sizes.applications = lib.mkForce 30;
    programs.zathura.options.zoom-max = 10000;
  }
  {
    services.udiskie = {
      enable = true;
      settings = {
        device_config = [
          {
            # ExtremeSSD
            id_uuid = ["ECFE-B921"];
            automount = true;
          }
          {
            # KEVIN-STICK
            id_uuid = ["F1F5-BF85"];
            automount = true;
          }
          {
            # Catch-all to prevent automounting random devices
            automount = false;
          }
        ];
      };
    };
  }
  {
    services.syncthing = {
      enable = true;
      tray.enable = true;
      settings = {
        inherit (inputs.niveK77pur-nixos.syncthing) devices;
        folders = {
          VinLudens-Sheets =
            inputs.niveK77pur-nixos.syncthing.folders.VinLudens-Sheets
            // {
              path = "~/Documents/VinLudens-Sheets";
              devices = with config.services.syncthing.settings.devices; [
                optiplex.name
                titan.name
                tuxedo.name
              ];
            };
          SN-Note-PDF =
            inputs.niveK77pur-nixos.syncthing.folders.SN-Note-PDF
            // {
              path = "~/Documents/Supernote-PDF-generated";
              devices = with config.services.syncthing.settings.devices; [
                optiplex.name
                titan.name
              ];
            };
        };
      };
    };
  }
  {
  }
]
