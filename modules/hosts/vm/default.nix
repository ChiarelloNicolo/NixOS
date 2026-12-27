# QEMU/KVM virtual machine (UEFI firmware, VirtIO disk).
{ config, ... }:

let
  inherit (config) owner;
  inherit (config.flake.modules) nixos;
in
{
  configurations.nixos.vm.module = {
    imports = [
      ./_hardware-configuration.nix
      nixos.base
      nixos.desktop
      nixos.disk
      nixos.limine
      nixos.secure-boot-tools
      # The keys must also be enrolled in the firmware, see README.md.
      nixos.limine-secure-boot
      nixos.vm-guest
    ];

    networking.hostName = "vm";

    services.openssh.enable = true;

    # Workaround for cursor problems on the virtual GPU.
    home-manager.users.${owner.username}.umbriel.settings.input.cursor.hardware_cursor = false;

    system.stateVersion = "26.11";
  };
}
