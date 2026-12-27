{
  flake.modules.nixos.base = {
    networking.networkmanager.enable = true;
    services.openssh.enable = true;
  };
}
