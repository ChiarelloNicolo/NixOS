# KDE Connect, also the daemon behind the phone-connect plugin.
{ lib, ... }:
{
  # Opens the firewall ports (TCP and UDP 1714-1764).
  flake.modules.nixos.kdeconnect = {
    programs.kdeconnect.enable = true;
    # Paired devices.
    persist.home = [ ".config/kdeconnect" ];
  };

  flake.modules.homeManager.kdeconnect = {
    services.kdeconnect.enable = true;

    # Only used through the plugin, so keep its apps out of the launcher. These
    # shadow the entries of the same name shipped by the package.
    xdg.desktopEntries =
      lib.mapAttrs
        (_: entry: {
          inherit (entry) name exec;
          icon = "kdeconnect";
          noDisplay = true;
        })
        {
          "org.kde.kdeconnect.app" = {
            name = "KDE Connect";
            exec = "kdeconnect-app";
          };
          "org.kde.kdeconnect.nonplasma" = {
            name = "KDE Connect Indicator";
            exec = "kdeconnect-indicator";
          };
          "org.kde.kdeconnect.sms" = {
            name = "KDE Connect SMS";
            exec = "kdeconnect-sms";
          };
        };
  };
}
