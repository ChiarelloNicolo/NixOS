# QEMU/KVM virtual machine (UEFI firmware, VirtIO disk).
{ config, ... }:

let
  inherit (config.flake.modules) nixos;
in
{
  configurations.nixos.vm.module = {
    imports = [
      ./_hardware-configuration.nix
      nixos.base
      nixos.desktop
      nixos.disk
      nixos.vm-guest
    ];

    networking.hostName = "vm";

    services.openssh.enable = true;

    system.stateVersion = "26.11";
  };
}
