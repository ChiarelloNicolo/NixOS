# Luciole file manager; gvfs provides trash, removable and network drives.
{
  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.luciole ];
      services.gvfs.enable = true;
      services.udisks2.enable = true;
    };
}
