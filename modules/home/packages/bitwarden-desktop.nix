{ config, lib, ... }:

with lib;

let
  cfg = config.modules.bitwarden-desktop;
in
{
  options.modules.bitwarden-desktop = {
    enable = mkEnableOption "Install Bitwarden Desktop Flatpak";
    autostart = mkEnableOption "Enable autostart for Bitwarden Desktop";
  };

  config = mkIf cfg.enable {
    modules.flatpak.enable = mkForce true;

    services.flatpak.packages = [ "com.bitwarden.desktop" ];

    services.flatpak.overrides."com.bitwarden.desktop" = {
      # Bitwarden's default key store is memfd_secret, but this disables hibernation
      Environment.SECURE_KEY_CONTAINER_BACKEND = "mlock";

      # Electron 43 tries to own org.freedesktop.StatusNotifierItem-<PID>-1 (PID 2 in Flatpak);
      # when blocked by the sandbox it falls back to XEmbed (xembedsniproxy), leaving a
      # pixelated systray icon alongside Plasma's Flatpak background-app icon
      # See: https://github.com/electron/electron/issues/53307
      "Session Bus Policy"."org.freedesktop.StatusNotifierItem-2-1" = "own";
    };

    # Autostart
    xdg.configFile."autostart/bitwarden.desktop" = mkIf cfg.autostart {
      source = config.lib.file.mkOutOfStoreSymlink "${config.xdg.dataHome}/flatpak/exports/share/applications/com.bitwarden.desktop.desktop";
    };

    # Persistence
    modules.impermanence.persistDirs = [ ".var/app/com.bitwarden.desktop" ];
  };
}
