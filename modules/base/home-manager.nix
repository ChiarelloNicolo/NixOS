# Home Manager as a NixOS module. The groups (`base`, `desktop`) add their own
# Home Manager modules to the user, see modules/flake/groups.nix.
{ config, inputs, ... }:

let
  inherit (config) owner;
in
{
  flake.modules.nixos.home-manager = {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
    };
  };

  flake.modules.homeManager.home-manager = {
    home = {
      inherit (owner) username;
      homeDirectory = "/home/${owner.username}";
      stateVersion = "26.11";
    };
  };
}
