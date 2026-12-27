# Secure Boot with lanzaboote. Leave disabled until the keys exist in
# /var/lib/sbctl (see hosts/laptop/README.md).
{ config, inputs, lib, pkgs, ... }:

{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  options.secureBoot.enable = lib.mkEnableOption "Secure Boot with own keys";

  config = lib.mkMerge [
    { environment.systemPackages = [ pkgs.sbctl ]; }

    (lib.mkIf config.secureBoot.enable {
      # Lanzaboote replaces the systemd-boot module.
      boot.loader.systemd-boot.enable = lib.mkForce false;
      boot.lanzaboote = {
        enable = true;
        pkiBundle = "/var/lib/sbctl";
        configurationLimit = 10;
      };
    })
  ];
}
