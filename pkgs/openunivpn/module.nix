self:
{ config, lib, pkgs, ... }:

let
  cfg = config.services.openunivpn;
  configFile = "/etc/openunivpn/config.conf";
in
{
  options.services.openunivpn = {
    enable = lib.mkEnableOption "the OpenUniVPN client service";
    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.openunivpn;
      description = "The OpenUniVPN package to use.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    boot.kernelModules = [ "tun" ];
    systemd.packages = [ cfg.package ];
    systemd.services.openunivpn = {
      wantedBy = [ "multi-user.target" ];
      unitConfig.ConditionPathExists = configFile;
      environment.OPENUNIVPN_CONFIG = configFile;
      path = [ config.networking.resolvconf.package ];
    };
  };
}
