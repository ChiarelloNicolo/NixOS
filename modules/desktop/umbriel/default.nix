# Umbriel has no Home Manager module: config.toml is generated from the
# `umbriel.settings` defined by the files in this directory.
{
  flake.modules.nixos.umbriel.programs.umbriel.enable = true;

  flake.modules.homeManager.umbriel =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      toml = pkgs.formats.toml { };
    in
    {
      options.umbriel.settings = lib.mkOption {
        type = toml.type;
        default = { };
        description = "Contents of umbriel/config.toml.";
      };

      config.xdg.configFile."umbriel/config.toml".source =
        toml.generate "umbriel-config.toml" config.umbriel.settings;
    };
}
