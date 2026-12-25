{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.mcp;
in {
  options.mcp = {
    enable = lib.mkEnableOption "mcp";
    arxiv.enable = lib.mkEnableOption "mcp-arxiv";
    trilium.enable = lib.mkEnableOption "mcp-trilium" // {default = true;};
  };

  config = lib.mkIf cfg.enable {
    programs.mcp = {
      enable = true;
      servers = {
        arxiv-mcp-server = {
          enabled = cfg.arxiv.enable;
          command = "${pkgs.uv}/bin/uvx";
          args = [
            "arxiv-mcp-server"
            "--storage-path"
            "/tmp/arxiv-mcp-server/papers"
          ];
        };
        trilium = {
          enabled = cfg.trilium.enable;
          type = "http";
          url = "https://wiki.kevinbiewesch.com/mcp";
          headers.Authorization = "Bearer {env:TRILIUM_ETAPI_TOKEN}";
        };
      };
    };
    age.secrets.trilium-etapi-token.file = ../../secrets/trilium-etapi-token.age;
  };
}
