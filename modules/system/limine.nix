# Limine boot loader, which can be themed (boot.loader.limine.style) and handles
# Secure Boot by itself. Being tried on the VM as a replacement for systemd-boot
# and lanzaboote.
{
  flake.modules.nixos.limine =
    { lib, ... }:
    {
      boot.loader.systemd-boot.enable = lib.mkForce false;
      boot.loader.limine = {
        enable = true;
        maxGenerations = 10;
      };
    };

  # Signs Limine with own keys, created on the first switch. Limine then checks its
  # menu, the kernels and the initrds against the hashes stored in the signed binary.
  # The keys still have to be enrolled in the firmware, see README.md.
  flake.modules.nixos.limine-secure-boot = {
    boot.loader.limine.secureBoot = {
      enable = true;
      autoGenerateKeys = true;
    };
  };
}
