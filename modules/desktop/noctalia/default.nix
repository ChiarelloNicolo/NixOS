# Noctalia shell. Home Manager merges the settings from all files in this
# directory into ~/.config/noctalia/config.toml and validates it at build time.
{ config, ... }:

let
  inherit (config) owner;
in
{
  flake.modules.nixos.noctalia =
    { pkgs, ... }:
    {
      programs.noctalia = {
        enable = true;
        systemd.enable = true;
        # NetworkManager, Bluetooth, UPower and power-profiles-daemon.
        recommendedServices.enable = true;
      };

      # External monitor brightness over DDC/CI (brightness.enable_ddcutil).
      hardware.i2c.enable = true;
      users.users.${owner.username}.extraGroups = [ "i2c" ];

      persist = {
        directories = [ "/var/lib/upower" ];
        # Settings changed in its window, plugins, clipboard and notification history.
        home = [
          {
            directory = ".local/state/noctalia";
            mode = "0700";
          }
        ];
      };

      environment.systemPackages = with pkgs; [
        adw-gtk3
        ddcutil
      ];
    };

  flake.modules.homeManager.noctalia =
    { pkgs, ... }:
    {
      # The service is started by the NixOS module; this only writes the config.
      programs.noctalia.enable = true;

      # Wallpaper shipped with Noctalia.
      home.file."Pictures/Wallpapers/noctalia-wallpaper.png".source =
        "${pkgs.noctalia}/share/noctalia/assets/noctalia-wallpaper.png";
    };
}
