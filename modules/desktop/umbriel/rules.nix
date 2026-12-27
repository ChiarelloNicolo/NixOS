# Window and layer rules.
{
  flake.modules.homeManager.desktop.umbriel.settings = {
    window_rule = [
      {
        blur = true;
        blur_optimized = false;
      }
      {
        match.app_id = "^dev.noctalia.Noctalia$";
        default_floating = true;
        default_floating_size_px = {
          width = 1080;
          height = 920;
        };
      }
      {
        match.app_id = "^dev.noctalia.UmbrielSharePicker$";
        default_floating = true;
        default_floating_size_px = {
          width = 800;
          height = 600;
        };
      }
      {
        match.title = "^(Picture-in-Picture|Picture in picture)$";
        default_floating = true;
        default_maximize = false;
        default_position = {
          x = 20;
          y = 20;
          anchor = "bottom_right";
        };
      }
      {
        match.app_id = "^steam$";
        default_floating = true;
      }
      {
        match = {
          app_id = "^steam$";
          title = "^[Ss]team$";
        };
        default_floating = false;
      }
      {
        match = {
          app_id = "^steam$";
          title = "^notificationtoasts_\\d+_desktop$";
        };
        default_position = {
          x = 10;
          y = 10;
          anchor = "bottom_right";
        };
        default_focused = false;
        default_pinned = true;
      }
    ];
    layer_rule = [
      {
        match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
        blur = true;
        blur_ignore_alpha = 0.5;
        blur_popups = true;
      }
      {
        match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
        blur_optimized = false;
      }
    ];
  };
}
