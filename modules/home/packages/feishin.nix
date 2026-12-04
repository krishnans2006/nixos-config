{ config, lib, pkgs, root, ... }:

with lib;

let
  cfg = config.modules.feishin;

  data = import (root + "/data/feishin-settings.nix");
  settingsFile = (pkgs.formats.json { }).generate "feishin-config.json" data.settings;

  feishin = pkgs.symlinkJoin {
    name = "feishin-${pkgs.feishin.version}";
    paths = [ pkgs.feishin ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram "$out/bin/feishin" \
        --set SERVER_LOCK ${escapeShellArg (boolToString data.server.lock)} \
        --set SERVER_NAME ${escapeShellArg data.server.name} \
        --set SERVER_TYPE ${escapeShellArg data.server.type} \
        --set SERVER_URL ${escapeShellArg data.server.url}
    '';
    inherit (pkgs.feishin) meta;
  };
in
{
  options.modules.feishin = {
    enable = mkEnableOption "Install Feishin";
    autostart = mkEnableOption "Enable autostart for Feishin";
  };

  config = mkIf cfg.enable {
    home.packages = [ feishin ];

    # Impermanence
    modules.impermanence.persistDirs = [
      ".config/feishin/Local Storage"  # Servers, auth, renderer settings
    ];

    # electron-store atomically rewrites config.json, so it must be a mutable
    # regular file rather than an xdg.configFile store symlink.
    home.activation = import (root + "/utils/seed-file.nix") { inherit lib config; } [
      {
        name = "seedFeishinConfig";
        file = ".config/feishin/config.json";
        force = false;
        source = settingsFile;
      }
    ];

    # Feishin atomically replaces config.json, so use systemd-persist
    systemd.user.services =
      import (root + "/utils/systemd-persist.nix") { inherit lib pkgs config; }
        [
          {
            name = "feishin-config";
            file = ".config/feishin/config.json";
          }
        ];

    # Autostart
    xdg.configFile."autostart/feishin.desktop" = mkIf cfg.autostart {
      source = "${feishin}/share/applications/feishin.desktop";
    };
  };
}
