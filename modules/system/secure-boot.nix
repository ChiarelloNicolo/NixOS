# Secure Boot with own keys, through lanzaboote. Import `secure-boot-tools` to
# create the keys, and add `secure-boot` once they exist in /var/lib/sbctl
# (see modules/hosts/laptop/README.md).
{ inputs, ... }:

{
  flake.modules.nixos.secure-boot-tools =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.sbctl ];
    };

  flake.modules.nixos.secure-boot =
    { lib, ... }:
    {
      imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

      # Lanzaboote replaces the systemd-boot module.
      boot.loader.systemd-boot.enable = lib.mkForce false;
      boot.lanzaboote = {
        enable = true;
        pkiBundle = "/var/lib/sbctl";
        configurationLimit = 10;
      };
    };
}
