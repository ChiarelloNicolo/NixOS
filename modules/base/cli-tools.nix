# Command line and development tools.
{
  flake.modules.nixos.cli-tools =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        wget
        nixfmt
      ];
      persist.home = [
        ".claude"
        # Last runs of the persistent user timers, such as the tldr update.
        ".local/share/systemd"
      ];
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
