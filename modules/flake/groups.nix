# Every `groups.<group>` lists features by name and becomes `nixos.<group>` and
# `homeManager.<group>`, with the parts that each feature has.
{ config, lib, ... }:

let
  inherit (config) owner;
  inherit (config.flake.modules) nixos homeManager;

  # The modules of one class, for the features that have one. A name found in neither
  # class is an error, or a typo would silently disable a feature.
  pick =
    modules: group: features:
    map (name: modules.${name}) (
      lib.filter (
        name:
        lib.throwIfNot (
          nixos ? ${name} || homeManager ? ${name}
        ) "groups.${group}: no NixOS or Home Manager module is called \"${name}\"" (modules ? ${name})
      ) features
    );
in
{
  options.groups = lib.mkOption {
    type = lib.types.attrsOf (lib.types.listOf lib.types.str);
    default = { };
    description = "Features imported together, by group.";
  };

  config.flake.modules = {
    nixos = lib.mapAttrs (group: features: {
      imports = pick nixos group features;
      home-manager.users.${owner.username}.imports = [ homeManager.${group} ];
    }) config.groups;

    homeManager = lib.mapAttrs (group: features: {
      imports = pick homeManager group features;
    }) config.groups;
  };
}
