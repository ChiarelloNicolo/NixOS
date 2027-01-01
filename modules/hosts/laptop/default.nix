{ config, ... }:

let
  inherit (config.flake.modules) nixos;
in
{
  configurations.nixos.laptop.module = {
    imports = [
      ./_hardware-configuration.nix
      nixos.base
      nixos.desktop
      nixos.disk
      nixos.impermanence
      nixos.virtualisation
    ];

    networking.hostName = "laptop";

    disko.devices.disk.main.device = "/dev/nvme0n1";

    # TPM2 unlock. The passphrase is asked if the TPM refuses or has no key enrolled.
    security.tpm2.enable = true;
    boot = {
      initrd.luks.devices.cryptroot.crypttabExtraOpts = [ "tpm2-device=auto" ];
      initrd.luks.devices.cryptswap.crypttabExtraOpts = [ "tpm2-device=auto" ];
      blacklistedKernelModules = [ "psmouse" ];
      kernelParams = [ "intel_iommu=on" ];
    };

    # Firmware and microcode. `fwupdmgr update` for firmware updates.
    hardware.enableRedistributableFirmware = true;
    hardware.cpu.intel.updateMicrocode = true;
    services = {
      fwupd.enable = true;
      displayManager.noctalia-greeter.settings.output = {
        layout = "eDP-1:0,0";
        scales = "eDP-1:1";
      };
      smartd.enable = true;
    };

    persist.directories = [
      {
        directory = "/var/lib/fwupd";
        user = "fwupd-refresh";
        group = "fwupd-refresh";
      }
    ];

    system.stateVersion = "26.11";
  };
}
