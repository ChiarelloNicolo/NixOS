# Luciole file manager; gvfs provides trash, removable and network drives.
{
  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.luciole ];
      services.gvfs.enable = true;

      # Otherwise xdg-open may pick another app that accepts folders, like VS Code.
      xdg.mime.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";
    };
}
