{ pkgs, inputs, ... }:

{
  imports = [ inputs.nixvim.homeModules.nixvim ];
  home.username = "nick";
  home.homeDirectory = "/home/nick";

  home.packages = with pkgs; [ fastfetch starship bat keepassxc htop hyprshot ];

  home.sessionVariables = { EDITOR = "nvim"; };

  home.file = { };

  home.stateVersion = "25.05";

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    settings.user = {
      name = "Nicolò Chiarello";
      email = "chiarello.nicolo1@gmail.com";
    };
  };

  programs.nixvim = {
    enable = true;
    plugins.lazy.enable = true;

  };

  programs.kitty = {
    enable = true;
    settings = { confirm_os_window_close = 0; };
  };

  programs.zsh = {
    enable = true;
    autocd = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history.size = 10000;
    initContent = ''
      eval "$(starship init zsh)"
    '';
  };

  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        hide_cursor = false;
        grace = 5;
      };
    };
  };

  programs.waybar.enable = true;

  programs.eza = {
    enable = true;
    colors = "auto";
    enableZshIntegration = true;
    git = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.lazygit = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zellij = {
    enable = true;
    enableZshIntegration = true;
  };

  services.swaync.enable = true;
  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;

    settings = {
      input = {
        kb_layout = "it";
      };  
    };
  };
}
