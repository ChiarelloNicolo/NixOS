# Nix and nixpkgs settings, and nh to rebuild and clean up.
{ config, ... }:

let
  inherit (config) owner;
in
{
  flake.modules.nixos.base = { config, ... }: {
    nixpkgs.config.allowUnfree = true;

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
    };

    programs.nh = {
      enable = true;
      flake = "${config.users.users.${owner.username}.home}/Repos/NixOS";
      # Replaces nix.gc: only one of the two should delete old generations.
      clean = {
        enable = true;
        dates = "weekly";
        # Without --no-gcroots it would also delete the `result` links and the direnv
        # shells of projects not used recently.
        extraArgs = "--keep 5 --keep-since 20d --no-gcroots";
      };
    };

    programs.nix-ld.enable = true;
  };
}
