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
      nixos.virtualisation
    ];

    networking.hostName = "laptop";

    disko.devices.disk.main.device = "/dev/nvme0n1";

    # TPM2 unlock. Until a TPM key is enrolled, the passphrase is asked.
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

    # SSD health. TRIM (fstrim) is on by default.
    services.smartd.enable = true;

    system.stateVersion = "26.11";
  };
}
