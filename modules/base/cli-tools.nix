# Command line and development tools.
{
  flake.modules.nixos.cli-tools =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        wget
        nixfmt
      ];
      persist.home = [ ".claude" ];
    };

  flake.modules.homeManager.cli-tools =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        claude-code
        fd
        duf
        sd
        pv
      ];

      programs.tealdeer.enable = true;
    };
}
