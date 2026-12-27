{
  flake.modules.homeManager.desktop =
    { config, ... }:

    let
      wallpaperDir = "${config.home.homeDirectory}/Pictures/Wallpapers";
      wallpaper = "${wallpaperDir}/noctalia-wallpaper.png";
    in
    {
      programs.noctalia.settings = {
        lockscreen.blur_intensity = 0.48;
        theme = {
          community_palette = "Nord Aurora";
          mode = "dark";
          wallpaper_scheme = "vibrant";
          templates = {
            builtin_ids = [
              "btop"
              "gtk3"
              "gtk4"
              "kitty"
              "luciole"
              "qt"
              "umbriel"
            ];
            community_ids = [ "lazyvim" ];
          };
        };
        wallpaper = {
          directory = wallpaperDir;
          directory_dark = wallpaperDir;
          directory_light = wallpaperDir;
          default.path = wallpaper;
          last.path = wallpaper;
        };
      };
    };
}
