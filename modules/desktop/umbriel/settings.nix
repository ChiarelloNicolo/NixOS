# General behaviour, appearance, input and layout.
{
  flake.modules.homeManager.desktop.umbriel.settings = {
    include = {
      files = [ ];
      optional.files = [
        "noctalia-shaders.toml"
        "noctalia.toml"
      ];
    };
    general = {
      xwayland = true;
      xwayland_native_resolution = true;
      show_cheatsheet = false;
      focus_on_activate = true;
    };
    environment = {
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
      QT_QPA_PLATFORM = "wayland";
      QT_QPA_PLATFORMTHEME = "gtk3";
      QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
    };
    appearance = {
      prefer_no_csd = true;
      corner_radius = 10;
      blur = {
        enabled = true;
        passes = 2;
        radius = 3;
        noise = 0.03;
        brightness = 1.0;
        contrast = 1.0;
        saturation = 1.0;
      };
    };
    input = {
      keyboard.numlock_toggle = true;
      touchpad = {
        tap = true;
        natural_scroll = true;
      };
      focus.follows_mouse = "sloppy";
      cursor = {
        theme = "capitaine-cursors";
        size = 24;
        hardware_cursor = false;
      };
    };
    workspaces.back_and_forth = true;
    layout = {
      mode = "scrolling";
      gap = 16;
      extent_presets = [
        0.33333
        0.5
        0.66667
      ];
      scrolling = {
        default_extent_fraction = 0.5;
        center_underfull_strip = false;
        center_focused = "never";
      };
    };
    hot_corners.top_left = {
      enabled = true;
      delay_ms = 500;
      action = "overview-open";
    };
    animation = {
      workspaces.curve = "spring:1,1000";
      windows_in = {
        duration_ms = 200;
        curve = "0.25,0.46,0.45,0.94";
      };
      windows_out = {
        duration_ms = 200;
        curve = "0.33,1.0,0.68,1.0";
      };
      windows_move.curve = "spring:1,800";
      windows_resize.curve = "spring:1,1000";
      overview.curve = "spring:1,900";
    };
  };
}
