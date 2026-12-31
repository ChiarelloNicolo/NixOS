# Virtual machines with QEMU/KVM, managed by virt-manager.
{ config, ... }:

let
  inherit (config) owner;
in
{
  flake.modules.nixos.virtualisation = {
    virtualisation.libvirtd.enable = true;
    programs.virt-manager.enable = true;
    # Pass USB devices to a guest from the virt-manager window.
    virtualisation.spiceUSBRedirection.enable = true;
    persist.directories = [ "/var/lib/libvirt" ];

    users.users.${owner.username}.extraGroups = [ "libvirtd" ];
  };
}
