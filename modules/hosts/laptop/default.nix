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
      nixos.secure-boot-tools
      # Uncomment after creating the keys, see README.md.
      # nixos.secure-boot
    ];

    networking.hostName = "laptop";

    disko.devices.disk.main.device = "/dev/nvme0n1";

    boot.loader.systemd-boot.enable = true;
    boot.loader.systemd-boot.configurationLimit = 10;
    boot.loader.efi.canTouchEfiVariables = true;

    # TPM2 unlock. Until a TPM key is enrolled, the passphrase is asked.
    security.tpm2.enable = true;
    boot.initrd.luks.devices.cryptroot.crypttabExtraOpts = [ "tpm2-device=auto" ];
    boot.initrd.luks.devices.cryptswap.crypttabExtraOpts = [ "tpm2-device=auto" ];

    zramSwap.enable = true;

    # Firmware and microcode. `fwupdmgr update` for firmware updates.
    hardware.enableRedistributableFirmware = true;
    hardware.cpu.intel.updateMicrocode = true;
    hardware.wirelessRegulatoryDatabase = true;
    services.fwupd.enable = true;

    # SSD health and TRIM.
    services.smartd.enable = true;
    services.fstrim.enable = true;

    hardware.bluetooth.powerOnBoot = true;

    # A laptop joins untrusted networks: SSH with keys only.
    services.openssh.settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };

    system.stateVersion = "26.11";
  };
}
