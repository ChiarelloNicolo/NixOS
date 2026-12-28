# Graphical boot splash, which also asks for the LUKS passphrase.
{
  flake.modules.nixos.desktop = {
    # The default theme (bgrt) keeps the firmware logo on screen and adds a small
    # NixOS logo at the bottom. Esc switches to the boot messages.
    boot.plymouth.enable = true;

    # Hides the kernel and systemd messages that would show around the splash.
    boot.kernelParams = [ "quiet" ];
  };
}
