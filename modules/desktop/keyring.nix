# GNOME Keyring, unlocked with the password typed at the greeter.
{
  flake.modules.nixos.keyring = {
    services.gnome.gnome-keyring.enable = true;
    programs.seahorse.enable = true;
  };
}
