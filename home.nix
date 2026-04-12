{ pkgs, inputs, ... }:

{
  imports = [ inputs.nixvim.homeModules.nixvim ];

  home = {
    username = "nick";
    homeDirectory = "/home/nick";

    packages = with pkgs; [
      fastfetch
      starship
      bat
      keepassxc
      htop
      hyprshot
      wofi
      firefox
      claude-code
    ];

    sessionVariables = { EDITOR = "nvim"; };
    stateVersion = "25.05";
  };

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    user = {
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
    settings.confirm_os_window_close = 0;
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

  programs.waybar = {
    enable = true;
    # Add waybar configuration here
  };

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
    settings.input.kb_layout = "it";
  };
}
