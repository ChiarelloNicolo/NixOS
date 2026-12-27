{ config, ... }:

let
  inherit (config) owner;
in
{
  flake.modules.nixos.base.users.users.${owner.username} = {
    isNormalUser = true;
    description = owner.name;
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "audio"
    ];
    # Change with `passwd` after the first login.
    initialPassword = "changeme";
  };
}
