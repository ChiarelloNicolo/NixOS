# QEMU/KVM virtual machine (UEFI firmware, VirtIO disk).
{ inputs, ... }:

{
  imports = [
    inputs.disko.nixosModules.disko
    ./disko.nix
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/desktop.nix
    ../../modules/guest.nix
  ];

  networking.hostName = "vm";
  guest.enable = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Compressed RAM swap, used before the disk swap declared in disko.nix.
  zramSwap.enable = true;

  system.stateVersion = "26.11";
}
