{ pkgs, inputs, ... }:

{
  imports = [
    inputs.nixvim.homeModules.nixvim
    inputs.noctalia.homeModules.default
  ];

  home = {
    username = "nick";
    homeDirectory = "/home/nick";

    packages = with pkgs; [
      btop
      fastfetch
      starship
      bat
      keepassxc
      htop
      hyprshot
      wofi
      firefox
      claude-code
      inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    sessionVariables = {
      EDITOR = "nvim";
    };
    stateVersion = "25.05";
  };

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

  programs.noctalia-shell = {
    enable = true;
    settings = {
      bar = {
        density = "compact";
        position = "top";
        showCapsule = true;
      };
    };
    colors = {
      mError = "#BF616A";
      mOnError = "#2E3440";
      mOnPrimary = "#2E3440";
      mOnSecondary = "#2E3440";
      mOnSurface = "#E5E9F0";
      mOnSurfaceVariant = "#D8DEE9";
      mOnTertiary = "#2E3440";
      mOnHover = "#E5E9F0";
      mOutline = "#4C566A";
      mPrimary = "#88C0D0";
      mSecondary = "#81A1C1";
      mShadow = "#000000";
      mSurface = "#2E3440";
      mHover = "#434C5E";
      mSurfaceVariant = "#3B4252";
      mTertiary = "#B48EAD";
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
    enable = false;
    enableZshIntegration = true;
  };

  services.swaync.enable = true;

    wayland.windowManager.hyprland.settings = {
      exec-once = [ "qs -c noctalia-shell" ];
    "$mod" = "SUPER";
    bind =
      [
        "$mod, F, exec, firefox"
        ", Print, exec, grimblast copy area"
      ]
      ++ (
        # workspaces
        # binds $mod + [shift +] {1..9} to [move to] workspace {1..9}
        builtins.concatLists (builtins.genList (i:
            let ws = i + 1;
            in [
              "$mod, code:1${toString i}, workspace, ${toString ws}"
              "$mod SHIFT, code:1${toString i}, movetoworkspace, ${toString ws}"
            ]
          )
          9)
      );
  };
}
