# Thermals, power profiles, battery and sleep.
{
  configurations.nixos.laptop.module =
    { config, pkgs, ... }:
    {
      services.thermald.enable = true;

      # MSI embedded controller, which gives UPower the charge thresholds. This build
      # supports more firmware versions than the in-kernel one.
      boot.extraModulePackages = [ config.boot.kernelPackages.msi-ec ];
      boot.kernelModules = [ "msi-ec" ];

      # Charge limit through UPower: it starts charging below 70% and stops at 80%, the
      # defaults of UPower's hardware database (CHARGE_LIMIT in 60-upower-battery.hwdb).
      # Enabled again at every boot and after resume.
      systemd.services.battery-charge-limit = {
        description = "Enable the UPower battery charge limit";
        wantedBy = [ "multi-user.target" ];
        wants = [ "upower.service" ];
        after = [
          "systemd-modules-load.service"
          "upower.service"
        ];
        serviceConfig.Type = "oneshot";
        path = [ config.systemd.package ];
        script = ''
          busctl call org.freedesktop.UPower \
            /org/freedesktop/UPower/devices/battery_BAT1 \
            org.freedesktop.UPower.Device EnableChargeThreshold b true
        '';
      };
      powerManagement.resumeCommands = "${config.systemd.package}/bin/systemctl restart --no-block battery-charge-limit.service";

      # AC: performance. Battery: balanced, or power-saver below 30%.
      # Only acts when the situation changes, so a manual choice is kept until then.
      systemd.services.power-profile-auto = {
        description = "Select the power profile from the power source";
        # Not multi-user.target: power-profiles-daemon starts after it, which would be
        # an ordering cycle.
        wantedBy = [ "graphical.target" ];
        wants = [ "power-profiles-daemon.service" ];
        after = [ "power-profiles-daemon.service" ];
        unitConfig.StartLimitIntervalSec = 0;
        serviceConfig.Type = "oneshot";
        path = [ pkgs.power-profiles-daemon ];
        script = ''
          ac=0
          for supply in /sys/class/power_supply/*; do
            if [ "$(cat "$supply/type")" = Mains ] && [ "$(cat "$supply/online")" = 1 ]; then
              ac=1
            fi
          done
          capacity=100
          for file in /sys/class/power_supply/BAT*/capacity; do
            if [ -r "$file" ]; then capacity=$(cat "$file"); fi
          done

          if [ "$ac" = 1 ]; then
            profile=performance
          elif [ "$capacity" -ge 30 ]; then
            profile=balanced
          else
            profile=power-saver
          fi

          state=/run/power-profile-auto
          if [ "$(cat "$state" 2>/dev/null)" != "$profile" ]; then
            powerprofilesctl set "$profile"
            echo "$profile" > "$state"
          fi
        '';
      };
      systemd.timers.power-profile-auto = {
        wantedBy = [ "timers.target" ];
        timerConfig.OnUnitActiveSec = "1min";
      };
      services.udev.extraRules = ''
        SUBSYSTEM=="power_supply", ACTION=="change", RUN+="${config.systemd.package}/bin/systemctl start --no-block power-profile-auto.service"
      '';

      # Lid: on battery, suspend and hibernate after two hours.
      services.logind.settings.Login = {
        HandleLidSwitch = "suspend-then-hibernate";
        HandleLidSwitchExternalPower = "suspend";
        HandleLidSwitchDocked = "ignore";
      };
      systemd.sleep.settings.Sleep.HibernateDelaySec = "2h";
    };
}
