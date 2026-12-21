{
  inputs,
  pkgs,
  lib,
  git,
  stylix-base16Scheme,
  config,
  ...
}:
lib.mkMerge [
  {
    # See: https://github.com/nix-community/home-manager/blob/master/docs/manual/usage/gpu-non-nixos.md
    targets.genericLinux.nixGL = {
      # Wrappers become a no-op if `packages` is unset
      inherit (inputs.nixgl) packages;
      defaultWrapper = "mesa";
      installScripts = ["mesa"];
    };
  }
  {
    home.sessionVariables.GIT_SSH = "/usr/bin/ssh";
    home.packages = [
      # pkgs.bitwarden-desktop ## See: https://github.com/NixOS/nixpkgs/issues/526914
    ];
    opencode.enable = true;
    slack.enable = true;
    gcloud.enable = true;
    ferdium.enable = true;
    glab.enable = true;
    keychain.enable = true;
    categories.enableAll = true;
    gaming.enableAll = false;
    zathura.withLilypondXdgOpen = true;
    git = {inherit (git) userName userEmail;};
    jj = {
      inherit (git) userName userEmail;
    };
    mrandr = {
      SCREEN = "eDP";
      OUTPUT = "DisplayPort-0";
    };
    programs.noctalia.settings.wallpaper.directory = "/home/kuni/Pictures/i3wallpapers/active";
    sx.base16Scheme = stylix-base16Scheme;
    hyprland = {
      enable = true;
      monitor = [
        {
          name = "eDP-1";
          scale = 1.6;
        }
        {
          name = "DP-1"; # TODO: Make sure it matches monitor by name and ID
          position = "auto-left";
          scale = 1 + 1.0 / 3;
        }
        {
          name = "HDMI-A-1";
          position = "auto-up";
        }
        {
          # monitor on dongle
          name = "desc:LG Electronics LG ULTRAFINE 0x00015B5D";
          position = "auto-right";
          scale = 1.6;
        }
        {
          # monitor on HDMI
          name = "desc:LG Electronics LG ULTRAFINE 502NTKF2L925";
          position = "auto-right";
          scale = 1.6;
        }
      ];
    };
    programs = {
      hyprlock.package = null; # nixpkgs hyprlock does not respect Fedora PAM config
      noctalia.package = lib.mkForce null; # nixpkgs noctalia lock screen does not respect Fedora PAM config
      topgrade.settings.misc.disable = [
        "hyprpm"
      ];
    };
    gammastep.fedoraGeoclueAgent = true;
    services = {
      ssh-agent.enable = true;
      tailscale-systray.enable = true;
    };
  }
  {
    programs.mcp = {
      enable = true;
      # servers.arxiv-mcp-server = {
      #   command = "${pkgs.uv}/bin/uvx";
      #   args = [
      #     "arxiv-mcp-server"
      #     "--storage-path"
      #     "/tmp/arxiv-mcp-server/papers"
      #   ];
      # };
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
                tuxedo.name
                titan.name
              ];
            };
          Curriculum-Vitae =
            inputs.niveK77pur-nixos.syncthing.folders.Curriculum-Vitae
            // {
              path = "~/Documents/Curriculum_vitae";
              devices = with config.services.syncthing.settings.devices; [
                optiplex.name
                tuxedo.name
              ];
            };
          Work-Applications =
            inputs.niveK77pur-nixos.syncthing.folders.Work-Applications
            // {
              path = "~/Documents/Applications";
              devices = with config.services.syncthing.settings.devices; [
                optiplex.name
                tuxedo.name
              ];
            };
          SN-Note-PDF =
            inputs.niveK77pur-nixos.syncthing.folders.SN-Note-PDF
            // {
              path = "~/Documents/SuperNote-PDFs";
              type = "receiveonly";
              devices = with config.services.syncthing.settings.devices; [
                optiplex.name
                tuxedo.name
              ];
            };
        };
      };
    };
  }
  {
    programs.television = {
      enable = true;
      channels = let
        bao = lib.getExe pkgs.openbao;
        jq = lib.getExe pkgs.jq;
      in {
        bao-approle = {
          metadata = {
            name = "bao approle";
            description = "View bao approle roles";
          };
          source.command = "${bao} list -format=json auth/approle/role | ${jq} --raw-output '.[]'";
          preview.command = "${bao} read auth/approle/role/{}";
        };
        bao-policy = {
          metadata = {
            name = "bao policy";
            description = "View bao policies";
          };
          source.command = "${bao} policy list -format=json | ${jq} --raw-output '.[]'";
          preview.command = "${bao} policy read {}";
        };
      };
    };
    home.packages = let
      fzf = lib.concatStringsSep " " (lib.concatLists [
        [
          (lib.getExe pkgs.fzf)
          "--style=full"
          "--bind 'focus:transform-preview-label:echo [ {} ]'"
          "--preview-window '60%,wrap,<60(up)'"
        ]
        (lib.optionals config.stylix.enable [
          "--color 'input-border:${config.lib.stylix.colors.withHashtag.magenta}'"
          "--color 'preview-border:${config.lib.stylix.colors.withHashtag.orange}'"
          "--color 'list-border:${config.lib.stylix.colors.withHashtag.green}'"
        ])
      ]);
      bao = lib.getExe pkgs.openbao;
      jq = lib.getExe pkgs.jq;
      baofzf-approle = pkgs.writeShellApplication (let
        preview_cmd = "${bao} read auth/approle/role/{}";
      in {
        name = "baofzf-approle";
        text = lib.concatStringsSep " \\\n| " [
          "${bao} list -format=json auth/approle/role"
          "${jq} --raw-output '.[]'"
          (lib.concatStringsSep " \\\n" [
            fzf
            "--preview '${preview_cmd}'"
            "--preview-window ~2"
            "--multi"
            "--list-label 'AppRole Roles'"
            "--prompt 'role> '"
            "--bind 'ctrl-r:become(${preview_cmd})'"
          ])
        ];
      });
      baofzf-policy = pkgs.writeShellApplication (let
        preview_cmd = "${bao} policy read {}";
      in {
        name = "baofzf-policy";
        text = lib.concatStringsSep " \\\n| " [
          "${bao} policy list -format=json"
          "${jq} --raw-output '.[]'"
          (lib.concatStringsSep " \\\n" [
            fzf
            "--preview '${preview_cmd}'"
            "--multi"
            "--list-label 'Policies'"
            "--prompt 'policy> '"
            "--bind 'ctrl-r:become(${preview_cmd})'"
          ])
        ];
      });
      baofzf = pkgs.writeShellApplication {
        name = "baofzf";
        text = let
          tools = builtins.listToAttrs (map (t: {
              inherit (t) name;
              value = t;
            }) [
              baofzf-approle
              baofzf-policy
            ]);
          fzf-opts = ''--input-label "Pick tool"'';
        in ''
          case "$(printf "${lib.concatStringsSep "\n" (builtins.attrNames tools)}" | ${fzf} ${fzf-opts})" in
            ${lib.concatMapAttrsStringSep "\n" (name: value: "${name}) ${lib.getExe value};;") tools}
          esac
        '';
      };
    in [baofzf];
  }
]
