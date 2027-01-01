# Zsh as login shell, with prompt and navigation tools.
{ config, ... }:

let
  inherit (config) owner;
in
{
  flake.modules.nixos.shell =
    { pkgs, ... }:
    {
      programs.zsh.enable = true;
      users.users.${owner.username}.shell = pkgs.zsh;
      persist.home = [
        ".local/share/direnv"
        ".local/share/zoxide"
        ".local/state/zsh"
      ];
    };

  flake.modules.homeManager.shell =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.zsh = {
        enable = true;
        autocd = true;
        # Zsh replaces the file when it saves it, so its whole directory must be kept.
        history.path = "${config.xdg.stateHome}/zsh/history";
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;
        historySubstringSearch.enable = true;
        # eza adds ls, ll, la, lt and lla.
        shellAliases = {
          # By name, so that they also get the flags of the eza alias.
          l = "eza --classify=auto";
          ll = "eza -la --classify=auto";
          cat = lib.getExe pkgs.bat;
          ff = lib.getExe pkgs.fastfetch;
          cd = "z";
          vi = lib.getExe config.programs.nixvim.build.package;
          vim = lib.getExe config.programs.nixvim.build.package;
          grep = "grep --color=auto";
          # Ask before overwriting or deleting.
          cp = "cp -i";
          mv = "mv -i";
          rm = "rm -i";
          # Errors of the current boot.
          jctl = "journalctl -p 3 -xb";
          # Finds the flake through programs.nh.flake; asks for the password by itself.
          rebuild = "nh os switch";
          cc = "claude";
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
}
