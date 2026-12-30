{ config, ... }:

let
  inherit (config) owner;
in
{
  flake.modules.nixos.git =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.git ];
    };

  flake.modules.homeManager.git = {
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
