# Nix and nixpkgs settings.
{
  flake.modules.nixos.base = {
    nixpkgs.config.allowUnfree = true;

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
    };
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 20d";
    };

    programs.nix-ld.enable = true;
  };
}
