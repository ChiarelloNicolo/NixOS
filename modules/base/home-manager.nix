# Home Manager as a NixOS module. `homeManager.base` goes to every host,
# `homeManager.desktop` only to hosts that import `nixos.desktop`.
{ config, inputs, ... }:

let
  inherit (config) owner;
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.base = {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      users.${owner.username}.imports = [ homeManager.base ];
    };
  };

  flake.modules.nixos.desktop.home-manager.users.${owner.username}.imports = [
    homeManager.desktop
  ];

  flake.modules.homeManager.base = {
    home = {
      inherit (owner) username;
      homeDirectory = "/home/${owner.username}";
      stateVersion = "26.11";
    };
    programs.home-manager.enable = true;
  };
}
