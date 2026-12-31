# Printing and scanning.
{ config, ... }:

let
  inherit (config) owner;
in
{
  flake.modules.nixos.printing =
    { pkgs, ... }:
    {
      services.printing = {
        enable = true;
        drivers = with pkgs; [
          gutenprint
          foomatic-db-ppds
        ];
        # "Print to PDF" virtual printer.
        cups-pdf.enable = true;
      };
      programs.system-config-printer.enable = true;
      persist.directories = [ "/var/lib/cups" ];

      # Discovery of network printers and scanners (mDNS).
      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };

      hardware.sane = {
        enable = true;
        extraBackends = [ pkgs.sane-airscan ];
      };
      environment.systemPackages = [ pkgs.simple-scan ];
      users.users.${owner.username}.extraGroups = [
        "lp"
        "scanner"
      ];
    };
}
