{
  flake.modules.homeManager.desktop = {
    programs.noctalia.settings = {
      brightness = {
        enable_ddcutil = true;
        minimum_brightness = 0.2;
      };
      control_center = {
        calendar.show_events_card = false;
        shortcuts = [
          { type = "wifi"; }
          { type = "bluetooth"; }
          { type = "nightlight"; }
          { type = "notification"; }
          { type = "power_profile"; }
          { type = "caffeine"; }
        ];
      };
      location.address = "Arzignano, Italy";
      shell = {
        polkit_agent = true;
        umbriel_overview_close_on_launch_enabled = true;
        launcher = {
          categories = false;
          category_icons_only = true;
          layout = "simple";
          show_session_button = false;
          show_settings_button = false;
        };
        greeter_sync.auto_sync = true;
        screenshot = {
          confirm_region = true;
          save_to_file = false;
        };
      };
    };
  };
}
