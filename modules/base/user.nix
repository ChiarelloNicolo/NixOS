{ config, ... }:

let
  inherit (config) owner;
in
{
  flake.modules.nixos.user = {
    users.users.${owner.username} = {
      isNormalUser = true;
      description = owner.name;
      extraGroups = [
        "networkmanager"
        "wheel"
        "video"
        "audio"
      ];
      # Change with `passwd` after the first login. Hosts with impermanence use a hash
      # file instead.
      initialPassword = "changeme";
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
