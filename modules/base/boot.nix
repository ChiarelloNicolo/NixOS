# Limine boot loader with Secure Boot, and compressed swap.
{
  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      boot.loader = {
        efi.canTouchEfiVariables = true;
        # Can be themed with `limine.style`; the default wallpaper has the NixOS logo.
        limine = {
          enable = true;
          maxGenerations = 10;
          # Limine is signed with own keys, created in /var/lib/sbctl on the first
          # installation. It checks its menu, the kernels and the initrds against
          # hashes stored in the signed binary. The keys must be enrolled in the
          # firmware by hand, see README.md.
          secureBoot = {
            enable = true;
            autoGenerateKeys = true;
          };
        };
      };
      environment.systemPackages = [ pkgs.sbctl ];

      # Compressed RAM swap, used before the disk swap declared in disk.nix.
      zramSwap.enable = true;
    };
}
