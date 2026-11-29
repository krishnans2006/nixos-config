{ config, lib, pkgs, root, ... }:

with lib;

let
  cfg = config.modules.feishin;
in
{
  options.modules.feishin = {
    enable = mkEnableOption "Install Feishin";
  };

  config = mkIf cfg.enable {
    home.packages = [ pkgs.feishin ];

    # Impermanence
    modules.impermanence.persistDirs = [
      ".config/feishin/Local Storage"  # Servers, auth
    ];

    # electron-store atomically rewrites config.json
    # which has all the actual app configuration
    systemd.user.services =
      import (root + "/utils/systemd-persist.nix") { inherit lib pkgs config; }
        [
          {
            name = "feishin-config";
            file = ".config/feishin/config.json";
          }
        ];
  };
}
