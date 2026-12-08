{
  description = "Home Manager configuration of kevin";

  inputs = {
    # Specify the source of Home Manager and Nixpkgs.
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixgl.url = "github:nix-community/nixGL";
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix.url = "github:ryantm/agenix";
    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia-plugins-official = {
      url = "github:noctalia-dev/official-plugins";
      flake = false;
    };
    noctalia-plugins-community = {
      url = "github:noctalia-dev/community-plugins";
      flake = false;
    };
    pipewire-screenaudio = {
      url = "github:IceDBorn/pipewire-screenaudio";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    multiverse.url = "github:fzakaria/nixpkgs-multiverse";
    niveK77pur-nixos.url = "github:niveK77pur/nixos";
  };

  outputs = inputs @ {
    nixpkgs,
    home-manager,
    nix-index-database,
    agenix,
    ...
  }: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      overlays = [
        (inputs.multiverse.lib.pinOverlay {
          pins = {
            mpv = "0.40.0"; # 0.42.0 crashes with a SIGSEGV
          };
          config.allowUnfree = true;
        })
      ];
    };
    inherit (pkgs) lib;
    git = {
      userEmail = "kevinbiewesch@yahoo.fr";
      userName = "Kevin Laurent Biewesch";
    };
    stylix-base16Scheme = "${pkgs.base16-schemes}/share/themes/everforest.yaml";
    #  {{{
    makeUser = user: modulePath: {
      "${user}" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;

        # Specify your home configuration modules here, for example,
        # the path to your home.nix.
        modules = [
          nix-index-database.homeModules.nix-index
          agenix.homeManagerModules.default
          {home.packages = [agenix.packages.${system}.default];}
          inputs.multiverse.homeManagerModules.default
          {
            multiverse = {
              enable = true;
              pins = {};
            };
          }
          ./nix/home.nix
          ./nix/categories.nix
          modulePath
        ];

        # Optionally use extraSpecialArgs
        # to pass through arguments to home.nix
        extraSpecialArgs = let
          helper = {
            # Create a cleaner alias for fish using a function
            makeFishAliasFunction = args:
              args
              // {
                wraps = args.body;
                description =
                  "alias: "
                  + (args.description or args.body);
              };
          };
        in {
          inherit
            system
            inputs
            helper
            git
            stylix-base16Scheme
            ;
          username = user;
        };
      };
    }; #  }}}
  in {
    homeConfigurations =
      lib.mergeAttrsList
      (map
        (f:
          makeUser (lib.removeSuffix ".nix" (baseNameOf f)) f)
        (lib.fileset.toList ./homeConfigurations));

    devShells.${system}.default = pkgs.mkShell {
      name = "home-manager";
      packages = [
        # python
        pkgs.ruff
        pkgs.isort
        pkgs.basedpyright

        # nix
        pkgs.nixd
        pkgs.nil
        pkgs.alejandra
        pkgs.statix

        # lua
        pkgs.lua-language-server
        pkgs.stylua
        pkgs.selene

        pkgs.fish-lsp
        pkgs.shfmt
        pkgs.shellcheck
      ];
    };
  };
}
# vim: fdm=marker

