# MSI GF63 Thin 11UC: i7-11800H, Intel UHD + NVIDIA RTX 3050, 16 GB RAM.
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
      # nixos.virtualisation # unused for now, uncomment to run virtual machines
    ];

    networking.hostName = "laptop";

    disko.devices.disk.main.device = "/dev/nvme0n1";

    # TPM2 unlock. The passphrase is asked if the TPM refuses or has no key enrolled.
    security.tpm2.enable = true;
    boot.initrd.luks.devices.cryptroot.crypttabExtraOpts = [ "tpm2-device=auto" ];
    boot.initrd.luks.devices.cryptswap.crypttabExtraOpts = [ "tpm2-device=auto" ];

    # Firmware and microcode. `fwupdmgr update` for firmware updates.
    hardware.enableRedistributableFirmware = true;
    hardware.cpu.intel.updateMicrocode = true;
    services.fwupd.enable = true;

    # The touchpad is on I2C, but the kernel also probes a PS/2 mouse port that doesn't
    # answer. The NVIDIA driver, which the boot waits for, seems to be held up by it
    # for over 6 seconds.
    boot.blacklistedKernelModules = [ "psmouse" ];

    # The kernel leaves the IOMMU off by default. It limits which memory devices can
    # access, against malicious Thunderbolt or PCIe hardware.
    boot.kernelParams = [ "intel_iommu=on" ];

    # Match the desktop: by default the greeter sorts outputs by name, which puts
    # HDMI-A-1 left of eDP-1, and scales the panel to 1.5. Outputs not listed here
    # go to the right with automatic scaling.
    services.displayManager.noctalia-greeter.settings.output = {
      layout = "eDP-1:0,0";
      scales = "eDP-1:1";
    };

    # SSD health. TRIM (fstrim) is on by default.
    services.smartd.enable = true;

    system.stateVersion = "26.11";
  };
}
