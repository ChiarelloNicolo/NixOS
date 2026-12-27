# The person these machines belong to, shared by all modules.
{ lib, ... }:

{
  options.owner = {
    username = lib.mkOption {
      type = lib.types.str;
      default = "nick";
    };
    name = lib.mkOption {
      type = lib.types.str;
      default = "Nicolò Chiarello";
    };
    email = lib.mkOption {
      type = lib.types.str;
      default = "chiarello.nicolo1@gmail.com";
    };
  };
}
