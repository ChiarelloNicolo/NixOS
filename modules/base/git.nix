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

    # Pager for diff, show, log and blame, and highlighting in `git add -p`.
    programs.delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        line-numbers = true;
        side-by-side = true;
        navigate = true; # n and N jump between files
      };
    };

    programs.lazygit = {
      enable = true;
      settings = {
        update = {
          method = "never";
          days = 0;
        };
        # Lazygit ignores git's pager, but delta still reads its options from the git
        # config. Lazygit fills in dark or light from the terminal's background.
        git.diffRenderers = [ { command = "delta --{{colorScheme}} --paging=never"; } ];
      };
    };
  };
}
