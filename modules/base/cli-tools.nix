# Command line and development tools.
{
  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        wget
        nixfmt
        nil
        uv
      ];
    };

  flake.modules.homeManager.base =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        btop
        fastfetch
        bat
        htop
        claude-code
        fd
        duf
        sd
        pv
        tealdeer
      ];
    };
}
