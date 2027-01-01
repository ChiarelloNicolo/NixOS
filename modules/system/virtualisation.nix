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

    # virt-manager keeps its connections in dconf, which impermanence doesn't preserve.
    home-manager.users.${owner.username}.dconf.settings."org/virt-manager/virt-manager/connections" = {
      autoconnect = [ "qemu:///system" ];
      uris = [ "qemu:///system" ];
    };
  };
}
