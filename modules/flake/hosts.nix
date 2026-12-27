# Every `configurations.nixos.<host>` becomes `nixosConfigurations.<host>`.
{
  config,
  inputs,
  lib,
  ...
}:

{
  options.configurations.nixos = lib.mkOption {
    type = lib.types.lazyAttrsOf (
      lib.types.submodule {
        options.module = lib.mkOption { type = lib.types.deferredModule; };
      }
    );
    default = { };
    description = "NixOS hosts.";
  };

  config.flake.nixosConfigurations = lib.mapAttrs (
    _: { module }: inputs.nixpkgs.lib.nixosSystem { modules = [ module ]; }
  ) config.configurations.nixos;
}
