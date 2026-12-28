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
      # eza adds ls, ll, la, lt and lla.
      shellAliases = {
        l = "eza --classify=auto";
        ll = "eza -la --classify=auto";
        cat = "bat";
        cd = "z";
        vi = "nvim";
        vim = "nvim";
        grep = "grep --color=auto";
        # Ask before overwriting or deleting.
        cp = "cp -i";
        mv = "mv -i";
        rm = "rm -i";
        make = "make -j$(nproc)";
        ninja = "ninja -j$(nproc)";
        n = "ninja";
        # Errors of the current boot.
        jctl = "journalctl -p 3 -xb";
      };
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

    # Loads a project's dev shell on entering its directory (`use flake` in .envrc).
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
  };

  flake.modules.homeManager.desktop.programs.zsh.shellAliases = {
    open = "xdg-open";
    c = "wl-copy";
    p = "wl-paste";
  };
}
