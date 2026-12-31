# Luciole file manager; gvfs provides trash, removable and network drives.
{
  flake.modules.nixos.files =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.luciole ];
      services.gvfs.enable = true;

      # Otherwise xdg-open may pick another app that accepts folders, like VS Code.
      xdg.mime.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";

      persist.home = [
        ".config/luciole"
        "Desktop"
        "Documents"
        "Downloads"
        "Music"
        "Pictures"
        "Repos"
        "Videos"
      ];
    };

  # Luciole's Places sidebar reads these directories from user-dirs.dirs.
  flake.modules.homeManager.files =
    { config, ... }:
    {
      xdg.userDirs = {
        enable = true;
        createDirectories = true;
        projects = "${config.home.homeDirectory}/Repos";

        # Unused: keep them out of the home directory and the sidebar.
        publicShare = null;
        templates = null;
      };
    };
}
