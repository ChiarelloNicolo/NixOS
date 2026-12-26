# Noctalia desktop: greeter, Umbriel, shell and Luciole, all from nixpkgs.
{ pkgs, ... }:

{
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      session.default = "umbriel";
      user.default = "nick";
      keyboard.layout = "it";
    };
  };

  programs.umbriel.enable = true;

  programs.noctalia = {
    enable = true;
    systemd.enable = true;
    # NetworkManager, Bluetooth, UPower and power-profiles-daemon.
    recommendedServices.enable = true;
  };

  # Luciole file manager; gvfs provides trash, removable and network drives.
  environment.systemPackages = [ pkgs.luciole ];
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;

  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
}
