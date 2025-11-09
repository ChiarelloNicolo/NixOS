{ config, pkgs, ... }:

{
  home.username = "nick";
  home.homeDirectory = "/home/nick";

  home.packages = [
    pkgs.fastfetch
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
  };

  home.file = {};

  home.stateVersion = "25.05";

  programs.home-manager.enable = true;
}
