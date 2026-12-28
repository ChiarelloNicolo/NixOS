{ config, ... }:

let
  inherit (config) owner;
in
{
  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      services.displayManager.noctalia-greeter = {
        enable = true;
        settings = {
          session.default = "umbriel";
          user.default = owner.username;
          keyboard.layout = "it";
          # Takes precedence over the default wallpaper synced by Noctalia.
          appearance.wallpaper.path = "${pkgs.noctalia}/share/noctalia/assets/noctalia-wallpaper.png";
        };
        # Lets Noctalia sync its appearance to the greeter without a password.
        passwordlessSyncUsers = [ owner.username ];
      };
    };
}
