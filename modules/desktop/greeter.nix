{ config, ... }:

let
  inherit (config) owner;
in
{
  flake.modules.nixos.desktop.services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      session.default = "umbriel";
      user.default = owner.username;
      keyboard.layout = "it";
    };
    # Lets Noctalia sync its appearance to the greeter without a password.
    passwordlessSyncUsers = [ owner.username ];
  };
}
