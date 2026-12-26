{ pkgs, inputs, ... }:

{
  imports = [ inputs.nixvim.homeModules.nixvim ];

  home = {
    username = "nick";
    homeDirectory = "/home/nick";
    packages = with pkgs; [
      btop
      fastfetch
      bat
      keepassxc
      htop
      firefox
      claude-code
    ];
    sessionVariables.EDITOR = "nvim";
    stateVersion = "26.11";
  };

  programs.home-manager.enable = true;

  # The service is started by the NixOS module; this only writes the config.
  programs.noctalia = {
    enable = true;
    settings = {
      bar.main.position = "top";
      # Authentication prompts for privileged actions.
      shell.polkit_agent = true;
    };
  };

  xdg.configFile."umbriel/config.toml".source = ./umbriel.toml;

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
    settings.confirm_os_window_close = 0;
  };

  programs.zsh = {
    enable = true;
    autocd = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history.size = 10000;
  };

  programs.starship.enable = true;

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
}
