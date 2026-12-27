# Zsh as login shell, with prompt and navigation tools.
{ config, ... }:

let
  inherit (config) owner;
in
{
  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      programs.zsh.enable = true;
      users.users.${owner.username}.shell = pkgs.zsh;
    };

  flake.modules.homeManager.base = {
    programs.zsh = {
      enable = true;
      autocd = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      historySubstringSearch.enable = true;
    };

    programs.starship.enable = true;

    programs.zoxide = {
      enable = true;
    };

    programs.eza = {
      enable = true;
      colors = "auto";
      git = true;
    };

    programs.fzf = {
      enable = true;
    };
  };
}
