self:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.univpn;
  appDir = "${cfg.package}/libexec/univpn";
  runtimeDir = "/run/univpn";
  stateDir = "/var/lib/univpn";
  wrapperDir = config.security.wrapperDir;
  helpers = {
    UniVPNCS = "serviceclient/UniVPNCS";
    UniVPNPromoteService = "promote/UniVPNPromoteService";
  };
  resources = [
    "UniVPN"
    "component"
    "driver"
    "fonts"
    "help"
    "image"
    "language"
    "serviceclient/legacy.so"
    "serviceclient/libgmcrypto.so"
    "serviceclient/libgmssl.so"
    "sysconfig.ini"
  ];
in
{
  options.programs.univpn = {
    enable = lib.mkEnableOption "the Leagsoft UniVPN client";
    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.univpn;
      description = "The UniVPN package to use.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    boot.kernelModules = [ "tun" ];

    # Match the vendor's helper layout, using NixOS-owned setuid wrappers.
    # Members of wheel can already elevate to root through the system policy.
    security.wrappers = lib.mapAttrs (name: _: {
      source = "${appDir}/wrappers/${name}";
      owner = "root";
      group = "wheel";
      permissions = "u+rx,g+rx,o-rwx";
      setuid = true;
    }) helpers;

    systemd.tmpfiles.rules = [
      "d ${runtimeDir} 0755 root root -"
      "d ${runtimeDir}/promote 0755 root root -"
      "d ${runtimeDir}/serviceclient 0755 root root -"
      "d ${stateDir} 0750 root wheel -"
      "d ${stateDir}/certificate 0750 root wheel -"
      "d ${stateDir}/config 0750 root wheel -"
      "d ${stateDir}/log 0750 root wheel -"
      "L+ ${runtimeDir}/certificate - - - - ${stateDir}/certificate"
      "L+ ${runtimeDir}/certinfo.txt - - - - ${stateDir}/certinfo.txt"
      "L+ ${runtimeDir}/config - - - - ${stateDir}/config"
      "L+ ${runtimeDir}/log - - - - ${stateDir}/log"
    ]
    ++ map (path: "L+ ${runtimeDir}/${path} - - - - ${appDir}/${path}") resources
    ++ lib.mapAttrsToList (name: path:
      "L+ ${runtimeDir}/${path} - - - - ${wrapperDir}/${name}"
    ) helpers;
  };
}
