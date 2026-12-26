# Umbriel has no Home Manager module: config.toml is generated from these files.
{ config, lib, pkgs, ... }:

let
  toml = pkgs.formats.toml { };

  settings =
    import ./settings.nix
    // import ./rules.nix
    // {
      keybinds = import ./keybinds.nix { inherit config lib pkgs; };
    };
in
{
  # VS Code is bound to Mod+Shift+E.
  home.packages = [ pkgs.vscode-fhs ];

  xdg.configFile."umbriel/config.toml".source = toml.generate "umbriel-config.toml" settings;
}
