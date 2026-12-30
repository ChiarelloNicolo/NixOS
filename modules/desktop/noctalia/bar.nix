{
  flake.modules.homeManager.noctalia = {
    programs.noctalia.settings = {
      bar.default = {
        capsule = true;
        capsule_fill = "surface_container";
        center = [
          "clock"
          "active_window"
        ];
        end = [
          "media"
          "tray"
          "privacy"
          "group:status"
          "phone-connect"
          "notifications"
        ];
        radius = 10;
        start = [
          "workspaces"
          "wallpaper"
          "bar"
        ];
        widget_spacing = 3;
        capsule_group = [
          {
            accordion = false;
            accordion_direction = "end";
            border_width = 1.0;
            enabled = true;
            fill = "surface_container";
            id = "status";
            members = [
              "network"
              "bluetooth"
              "volume"
              "brightness"
              "battery"
              "power_profile"
            ];
            opacity = 1.0;
            padding = 6.0;
          }
        ];
      };
      widget = {
        bar.type = "noctalia/umbriel-companion:bar";
        bluetooth.hide_when_no_connected_device = true;
        brightness.peek = true;
        clock = {
          anchor = true;
          format = "{:%~a %d/%m  %H:%M}";
        };
        media = {
          peek = true;
          hide_when_no_media = true;
        };
        network.peek = true;
        phone-connect.type = "icefish/phone-connect:bar";
        privacy.hide_inactive = true;
        tray.drawer = true;
        volume.peek = true;
      };
    };
  };
}
