# Noctalia desktop: greeter, Umbriel, shell and Luciole, all from nixpkgs.
{ pkgs, ... }:

{
  imports = [ ./printing.nix ];

  # GNOME Keyring, unlocked with the password typed at the greeter.
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  programs.seahorse.enable = true;

  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      session.default = "umbriel";
      user.default = "nick";
      keyboard.layout = "it";
    };
    # Lets Noctalia sync its appearance to the greeter without a password.
    passwordlessSyncUsers = [ "nick" ];
  };

  programs.umbriel.enable = true;

  programs.noctalia = {
    enable = true;
    systemd.enable = true;
    # NetworkManager, Bluetooth, UPower and power-profiles-daemon.
    recommendedServices.enable = true;
  };

  # Opens the firewall ports (TCP and UDP 1714-1764).
  programs.kdeconnect.enable = true;

  # External monitor brightness over DDC/CI (brightness.enable_ddcutil).
  hardware.i2c.enable = true;
  users.users.nick.extraGroups = [ "i2c" ];

  # Needed by the Noctalia GTK theme template.
  programs.dconf.enable = true;

  # Luciole file manager; gvfs provides trash, removable and network drives.
  environment.systemPackages = with pkgs; [
    luciole
    adw-gtk3
    capitaine-cursors # cursor theme set in umbriel.toml
    ddcutil
    # Plugin dependencies: phone-connect
    glib # gdbus
    sshfs
    # file-search
    jq
    ncdu
    ripgrep
    # default-apps
    xdg-utils
  ];
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    dejavu_fonts
    liberation_ttf
    nerd-fonts.jetbrains-mono
    nerd-fonts.meslo-lg
    nerd-fonts.fantasque-sans-mono
  ];
}
