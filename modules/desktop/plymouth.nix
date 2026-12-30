# Graphical boot splash, which also asks for the LUKS passphrase.
{
  flake.modules.nixos.plymouth =
    { config, lib, ... }:
    {
      # The default theme (bgrt) keeps the firmware logo on screen and adds a small
      # NixOS logo at the bottom. Esc switches to the boot messages.
      boot.plymouth.enable = true;

      # Outside the initrd, the NixOS module leaves bgrt pointing at the images of the
      # plain plymouth package, without the NixOS logo. The paths in the initrd copy are
      # corrected, so use it everywhere: the splash often starts after the initrd, when
      # the graphics driver loads, and it also shows at shutdown.
      environment.etc."plymouth/themes".source =
        lib.mkForce
          config.boot.initrd.systemd.contents."/etc/plymouth/themes".source;

      # Hides the kernel and systemd messages that would show around the splash.
      boot.kernelParams = [ "quiet" ];
    };
}
