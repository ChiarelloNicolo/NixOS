# Shell aliases that need a graphical session.
{
  flake.modules.homeManager.shell-aliases =
    { lib, pkgs, ... }:
    {
      programs.zsh.shellAliases = {
        open = lib.getExe' pkgs.xdg-utils "xdg-open";
        c = lib.getExe' pkgs.wl-clipboard "wl-copy";
        p = lib.getExe' pkgs.wl-clipboard "wl-paste";
      };
    };
}
