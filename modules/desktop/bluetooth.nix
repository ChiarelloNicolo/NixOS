# Bluetooth itself is enabled by Noctalia's recommendedServices.
{
  flake.modules.nixos.bluetooth.hardware.bluetooth.powerOnBoot = false;
}
