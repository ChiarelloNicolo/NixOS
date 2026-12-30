{
  flake.modules.homeManager.noctalia = {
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
        # Setting this list replaces the defaults, so they are repeated here.
        session.actions = [
          {
            action = "lock";
            shortcut = "1";
          }
          {
            action = "logout";
            shortcut = "2";
          }
          {
            action = "lock_and_suspend";
            shortcut = "3";
          }
          # No built-in action; the session is locked by lock_before_suspend.
          {
            action = "command";
            label = "Hibernate";
            glyph = "hibernate";
            command = "systemctl hibernate";
            shortcut = "4";
          }
          {
            action = "reboot";
            shortcut = "5";
          }
          {
            action = "shutdown";
            shortcut = "6";
            variant = "destructive";
          }
        ];
      };
    };
  };
}
