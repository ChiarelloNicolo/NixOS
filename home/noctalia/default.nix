# Noctalia settings. Home Manager merges the imported files into
# ~/.config/noctalia/config.toml and validates it at build time.
{ pkgs, ... }:

{
  imports = [
    ./appearance.nix
    ./bar.nix
    ./plugins.nix
    ./shell.nix
  ];

  # The service is started by the NixOS module; this only writes the config.
  programs.noctalia.enable = true;

  # Daemon used by the phone-connect plugin.
  services.kdeconnect.enable = true;

  # Wallpaper shipped with Noctalia.
  home.file."Pictures/Wallpapers/noctalia-wallpaper.png".source =
    "${pkgs.noctalia}/share/noctalia/assets/noctalia-wallpaper.png";
}
