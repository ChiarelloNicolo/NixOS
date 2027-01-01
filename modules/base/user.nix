{ config, ... }:

let
  inherit (config) owner;
in
{
  flake.modules.nixos.user = {
    # `passwd` replaces /etc/shadow, so that file can't be kept. The hash is not in this
    # repository, which is public: see README.md. Without it nobody can log in.
    users.mutableUsers = false;
    users.users.${owner.username} = {
      isNormalUser = true;
      description = owner.name;
      extraGroups = [
        "networkmanager"
        "wheel"
        "video"
        "audio"
      ];
      hashedPasswordFile = "/persist/passwords/${owner.username}";
    };
    persist.home = [
      {
        directory = ".gnupg";
        mode = "0700";
      }
      {
        directory = ".ssh";
        mode = "0700";
      }
    ];
  };
}
