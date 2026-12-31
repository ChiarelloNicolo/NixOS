# Bluetooth itself is enabled by Noctalia's recommendedServices.
{
  flake.modules.nixos.bluetooth = {
    hardware.bluetooth.powerOnBoot = false;
    persist.directories = [
      {
        directory = "/var/lib/bluetooth";
        mode = "0700";
      }
    ];
  };
}
