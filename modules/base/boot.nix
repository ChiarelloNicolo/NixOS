# Boot loader and compressed swap.
{
  flake.modules.nixos.base = {
    boot.loader = {
      efi.canTouchEfiVariables = true;
      systemd-boot = {
        enable = true;
        configurationLimit = 10;
        # Editing the kernel command line would give root access.
        editor = false;
      };
    };

    # Compressed RAM swap, used before the disk swap declared in disk.nix.
    zramSwap.enable = true;
  };
}
