# Cursor theme of the greeter, the compositor and the apps.
let
  name = "capitaine-cursors";
  size = 24;
in
{
  flake.modules.nixos.cursor =
    { pkgs, ... }:
    {
      # The greeter runs before login and can't see the user's Home Manager packages.
      services.displayManager.noctalia-greeter = {
        cursorTheme = {
          package = pkgs.capitaine-cursors;
          inherit name;
        };
        settings.cursor.size = size;
      };
    };

  flake.modules.homeManager.cursor =
    { pkgs, ... }:
    {
      home.pointerCursor = {
        enable = true;
        package = pkgs.capitaine-cursors;
        inherit name size;
      };

      umbriel.settings.input.cursor = {
        theme = name;
        inherit size;
      };

      # GTK apps on Wayland read the cursor from dconf. Set only these keys: the gtk
      # module would also manage files next to the ones that Noctalia generates.
      dconf.settings."org/gnome/desktop/interface" = {
        cursor-theme = name;
        cursor-size = size;
      };
    };
}
