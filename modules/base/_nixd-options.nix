# Option sets that nixd completes in Neovim, taken from this flake. Not a module:
# neovim.nix passes it to nixd as an expression.
flake:

let
  # The host that imports the most modules.
  nixos = flake.nixosConfigurations.laptop.options;
  homeManager = nixos.home-manager.users.type.getSubOptions [ ];

  # The little nixd looks at to complete below an option.
  submodule = options: {
    _type = "option";
    type = {
      name = "submodule";
      getSubOptions = _: options;
    };
  };
  attrsOf = options: {
    _type = "option";
    type = {
      name = "attrsOf";
      nestedTypes.elemType = (submodule options).type;
    };
  };
in
{
  inherit nixos homeManager;

  # nixd takes the path of an option from the enclosing function, or from the top of
  # the file if there is none, as in `flake.modules.nixos.audio.services = { }`.
  dendritic = {
    flake.modules = {
      nixos = attrsOf nixos;
      homeManager = attrsOf homeManager;
    };
    configurations.nixos = attrsOf { module = submodule nixos; };
  };
}
