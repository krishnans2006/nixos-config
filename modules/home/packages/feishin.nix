{ config, lib, pkgs, ... }:

with lib;

let
  cfg = config.modules.feishin;
in
{
  options.modules.feishin = {
    enable = mkEnableOption "Install Feishin";
  };

  config = mkIf cfg.enable { home.packages = [ pkgs.feishin ]; };
}
