# KDE Connect, also the daemon behind the phone-connect plugin.
{
  # Opens the firewall ports (TCP and UDP 1714-1764).
  flake.modules.nixos.desktop.programs.kdeconnect.enable = true;

  flake.modules.homeManager.desktop.services.kdeconnect.enable = true;
}
