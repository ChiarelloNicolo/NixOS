{ config, ... }:

let
  inherit (config) owner;
in
{
  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.git ];
    };

  flake.modules.homeManager.base = {
    programs.git = {
      enable = true;
      settings = {
        user = { inherit (owner) name email; };
        init.defaultBranch = "main";
      };
    };

    programs.lazygit = {
      enable = true;
      settings = {
        update = {
          method = "never";
          days = 0;
        };
      };
    };
  };
}
