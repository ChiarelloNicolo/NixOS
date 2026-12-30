# Programs are referenced by their store path, so a binding cannot point to a
# program that is not installed.
{
  flake.modules.homeManager.umbriel =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:

    let
      noctalia = lib.getExe config.programs.noctalia.package;
      kitty = lib.getExe config.programs.kitty.package;
      firefox = lib.getExe osConfig.programs.firefox.finalPackage;
      luciole = lib.getExe pkgs.luciole;
      btop = lib.getExe pkgs.btop;
      code = lib.getExe pkgs.vscode-fhs;
    in
    {
      umbriel.settings.keybinds = {
        "Mod+Return" = {
          action = "spawn ${kitty}";
          repeat = false;
        };
        "Mod+B" = {
          action = "spawn ${firefox}";
          repeat = false;
        };
        "Mod+Shift+E" = {
          action = "spawn ${code}";
          repeat = false;
        };
        "Mod+E" = {
          action = "spawn ${luciole}";
          repeat = false;
        };
        "Ctrl+Shift+Escape" = {
          action = "spawn ${kitty} ${btop}";
          repeat = false;
        };
        Mod = "spawn ${noctalia} msg panel-toggle launcher";
        "Mod+Ctrl+Return" = {
          action = "spawn ${noctalia} msg panel-toggle launcher";
          repeat = false;
        };
        "Mod+Shift+Return" = {
          action = "spawn ${noctalia} msg panel-toggle wallpaper";
          repeat = false;
        };
        "Mod+S" = {
          action = "spawn ${noctalia} msg panel-toggle control-center";
          repeat = false;
        };
        "Mod+Shift+S" = {
          action = "spawn ${noctalia} msg settings-toggle";
          repeat = false;
        };
        "Mod+Alt+L" = {
          action = "spawn ${noctalia} msg session lock";
          repeat = false;
        };
        "Mod+Shift+Q" = {
          action = "spawn ${noctalia} msg panel-toggle session";
          repeat = false;
        };
        "Mod+V" = {
          action = "spawn ${noctalia} msg panel-toggle clipboard";
          repeat = false;
        };
        "Mod+N" = {
          action = "spawn ${noctalia} msg panel-toggle noctalia/notes:panel";
          repeat = false;
        };
        XF86AudioRaiseVolume = {
          action = "spawn ${noctalia} msg volume-up";
          allow_when_locked = true;
        };
        XF86AudioLowerVolume = {
          action = "spawn ${noctalia} msg volume-down";
          allow_when_locked = true;
        };
        XF86AudioMute = {
          action = "spawn ${noctalia} msg volume-mute";
          allow_when_locked = true;
          repeat = false;
        };
        XF86AudioMicMute = {
          action = "spawn ${noctalia} msg mic-mute";
          allow_when_locked = true;
          repeat = false;
        };
        XF86AudioPlay = {
          action = "spawn ${noctalia} msg media toggle";
          allow_when_locked = true;
          repeat = false;
        };
        XF86AudioPause = {
          action = "spawn ${noctalia} msg media pause";
          allow_when_locked = true;
          repeat = false;
        };
        XF86AudioNext = {
          action = "spawn ${noctalia} msg media next";
          allow_when_locked = true;
        };
        XF86AudioPrev = {
          action = "spawn ${noctalia} msg media previous";
          allow_when_locked = true;
        };
        XF86MonBrightnessUp = {
          action = "spawn ${noctalia} msg brightness-up";
          allow_when_locked = true;
        };
        XF86MonBrightnessDown = {
          action = "spawn ${noctalia} msg brightness-down";
          allow_when_locked = true;
        };
        "Mod+Q" = {
          action = "window-close";
          repeat = false;
        };
        "Mod+H" = "window-focus-left";
        "Mod+L" = "window-focus-right";
        "Mod+K" = "window-focus-up";
        "Mod+J" = "window-focus-down";
        "Mod+Home" = "column-focus-first";
        "Mod+End" = "column-focus-last";
        "Mod+Ctrl+H" = "column-move-left";
        "Mod+Ctrl+L" = "column-move-right";
        "Mod+Ctrl+K" = "window-move-up";
        "Mod+Ctrl+J" = "window-move-down";
        "Mod+Ctrl+Home" = "column-move-to-first";
        "Mod+Ctrl+End" = "column-move-to-last";
        "Mod+Shift+H" = "output-focus-left";
        "Mod+Shift+L" = "output-focus-right";
        "Mod+Shift+K" = "output-focus-up";
        "Mod+Shift+J" = "output-focus-down";
        "Mod+Shift+Ctrl+H" = "column-move-to-output-left";
        "Mod+Shift+Ctrl+L" = "column-move-to-output-right";
        "Mod+Shift+Ctrl+K" = "column-move-to-output-up";
        "Mod+Shift+Ctrl+J" = "column-move-to-output-down";
        "Mod+Shift+V" = {
          action = "window-focus-switch-floating";
          repeat = false;
        };
        "Mod+BracketLeft" = "window-consume-or-expel-left";
        "Mod+BracketRight" = "window-consume-or-expel-right";
        "Mod+Comma" = "window-consume-from-right";
        "Mod+Period" = "window-consume-or-expel-right";
        "Mod+R" = "window-cycle-primary-extent";
        "Mod+Shift+R" = "window-cycle-primary-extent-back";
        "Mod+Ctrl+Shift+R" = "window-cycle-secondary-extent";
        "Mod+Minus" = "window-modify-primary-extent -0.1";
        "Mod+Equal" = "window-modify-primary-extent +0.1";
        "Mod+Shift+Minus" = "window-modify-secondary-extent -0.1";
        "Mod+Shift+Equal" = "window-modify-secondary-extent +0.1";
        "Mod+Ctrl+F" = "window-set-primary-extent 1.0";
        "Mod+C" = "column-center";
        "Mod+F" = {
          action = "window-toggle-maximize";
          repeat = false;
        };
        "Mod+Shift+F" = {
          action = "window-toggle-fullscreen";
          repeat = false;
        };
        "Mod+M" = {
          action = "window-toggle-maximize-to-edges";
          repeat = false;
        };
        "Mod+T" = {
          action = "window-toggle-floating";
          repeat = false;
        };
        "Mod+W" = {
          action = "column-toggle-tabbed";
          repeat = false;
        };
        "Mod+O" = {
          action = "overview-toggle";
          repeat = false;
        };
        "Mod+WheelDown" = {
          action = "workspace-next";
          cooldown_ms = 150;
        };
        "Mod+WheelUp" = {
          action = "workspace-previous";
          cooldown_ms = 150;
        };
        "Mod+Ctrl+WheelDown" = {
          action = "column-move-to-workspace-next";
          cooldown_ms = 150;
        };
        "Mod+Ctrl+WheelUp" = {
          action = "column-move-to-workspace-previous";
          cooldown_ms = 150;
        };
        "Mod+WheelRight" = "window-focus-right";
        "Mod+WheelLeft" = "window-focus-left";
        "Mod+Ctrl+WheelRight" = "column-move-right";
        "Mod+Ctrl+WheelLeft" = "column-move-left";
        "Mod+Shift+WheelDown" = "window-focus-right";
        "Mod+Shift+WheelUp" = "window-focus-left";
        "Mod+Ctrl+Shift+WheelDown" = "column-move-right";
        "Mod+Ctrl+Shift+WheelUp" = "column-move-left";
        "Mod+Tab" = "workspace-focus-last";
        "Mod+1" = "workspace-switch --index 1";
        "Mod+2" = "workspace-switch --index 2";
        "Mod+3" = "workspace-switch --index 3";
        "Mod+4" = "workspace-switch --index 4";
        "Mod+5" = "workspace-switch --index 5";
        "Mod+6" = "workspace-switch --index 6";
        "Mod+7" = "workspace-switch --index 7";
        "Mod+8" = "workspace-switch --index 8";
        "Mod+9" = "workspace-switch --index 9";
        "Mod+Ctrl+1" = "column-move-to-workspace --index 1";
        "Mod+Ctrl+2" = "column-move-to-workspace --index 2";
        "Mod+Ctrl+3" = "column-move-to-workspace --index 3";
        "Mod+Ctrl+4" = "column-move-to-workspace --index 4";
        "Mod+Ctrl+5" = "column-move-to-workspace --index 5";
        "Mod+Ctrl+6" = "column-move-to-workspace --index 6";
        "Mod+Ctrl+7" = "column-move-to-workspace --index 7";
        "Mod+Ctrl+8" = "column-move-to-workspace --index 8";
        "Mod+Ctrl+9" = "column-move-to-workspace --index 9";
        "Ctrl+Shift+1" = {
          action = "spawn ${noctalia} msg screenshot-region";
          repeat = false;
        };
        "Ctrl+Shift+2" = {
          action = "spawn ${noctalia} msg screenshot-fullscreen";
          repeat = false;
        };
        "Ctrl+Shift+3" = {
          action = "spawn ${noctalia} msg screenshot-window";
          repeat = false;
        };
        "Mod+Escape" = {
          action = "shortcuts-inhibit-toggle";
          allow_when_inhibited = true;
          repeat = false;
        };
        "Mod+Shift+Escape" = {
          action = "cheatsheet-toggle";
          repeat = false;
        };
        "Ctrl+Alt+Delete" = {
          action = "session-quit";
          repeat = false;
        };
        "Mod+Shift+P" = {
          action = "dpms-off";
          repeat = false;
        };
        "Mod+P" = {
          action = "window-toggle-pinned";
          repeat = false;
        };
        "Mod+F1" = "window-focus-next";
        "Mod+Alt+Right" = "column-focus-tab-next";
        "Mod+Alt+Left" = "column-focus-tab-previous";
        "Mod+Shift+Space" = {
          action = "window-move-to-scratchpad";
          repeat = false;
        };
        "Mod+Space" = "scratchpad-toggle";
        "Mod+Ctrl+Space" = {
          action = "window-restore-from-scratchpad";
          repeat = false;
        };
      };
    };
}
