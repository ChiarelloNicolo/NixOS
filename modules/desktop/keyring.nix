# GNOME Keyring, unlocked with the password typed at the greeter.
{
  flake.modules.nixos.desktop = {
    services.gnome.gnome-keyring.enable = true;
    security.pam.services.greetd.enableGnomeKeyring = true;
    programs.seahorse.enable = true;
  };
}
