# State that must survive a reboot, declared by the feature it belongs to. It has no effect
# on hosts without `nixos.impermanence`, where everything is kept.
{ lib, ... }:

let
  # A path, or an attribute set with `directory` and its `mode`, `user` or `group`. On
  # hosts with impermanence these are applied at every boot (0755 by default), so
  # private directories must set their mode.
  paths =
    description:
    lib.mkOption {
      type = with lib.types; listOf (either str (attrsOf str));
      default = [ ];
      inherit description;
    };
in
{
  flake.modules.nixos.persist.options.persist = {
    directories = paths "System directories to keep, as absolute paths.";
    home = paths "Directories to keep in the owner's home, relative to it.";
  };
}
