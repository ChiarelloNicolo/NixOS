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
        lockscreen_widgets = {
          enabled = false;
          schema_version = 2;
          widget_order = [
            "lockscreen-login-box@eDP-1"
            "lockscreen-login-box@HDMI-A-1"
          ];
          grid = {
            cell_size = 16;
            major_interval = 4;
            visible = true;
          };
          widget = {
            "lockscreen-login-box@HDMI-A-1" = {
              box_height = 196.0;
              box_width = 810.0;
              cx = 960.0;
              cy = 898.0;
              output = "HDMI-A-1";
              placement_height = 1080.0;
              placement_width = 1920.0;
              rotation = 0.0;
              type = "login_box";
              settings = {
                background_color = "surface_container";
                background_opacity = 0.88;
                background_radius = 12.0;
                center_password_text = false;
                input_opacity = 1.0;
                input_radius = 6.0;
                layout = "regular";
                show_caps_lock = true;
                show_keyboard_layout = true;
                show_login_button = true;
                show_media = true;
                show_media_controls = true;
                show_password_reveal = true;
                show_session_buttons = true;
                show_unlock_hint = true;
                show_weather = true;
              };
            };
            "lockscreen-login-box@eDP-1" = {
              box_height = 196.0;
              box_width = 810.0;
              cx = 960.0;
              cy = 898.0;
              output = "eDP-1";
              placement_height = 1080.0;
              placement_width = 1920.0;
              rotation = 0.0;
              type = "login_box";
              settings = {
                background_color = "surface_container";
                background_opacity = 0.88;
                background_radius = 12.0;
                center_password_text = false;
                input_opacity = 1.0;
                input_radius = 6.0;
                layout = "regular";
                show_caps_lock = true;
                show_keyboard_layout = true;
                show_login_button = true;
                show_media = true;
                show_media_controls = true;
                show_password_reveal = true;
                show_session_buttons = true;
                show_unlock_hint = true;
                show_weather = true;
              };
            };
          };
        };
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
          monitors = {
            HDMI-A-1.path = wallpaper;
            eDP-1.path = wallpaper;
          };
        };
      };
    };
}
