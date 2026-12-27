# Provides `flake.modules.<class>.<name>`, where the NixOS and Home Manager
# modules are stored. Definitions with the same name in several files are merged.
{ inputs, ... }:

{
  imports = [ inputs.flake-parts.flakeModules.modules ];

  systems = [ "x86_64-linux" ];
}
