{
  flake.modules.nixos.networking = {
    networking = {
      networkmanager.enable = true;
      # Enabled by NetworkManager, but only useful with a mobile broadband modem.
      modemmanager.enable = false;
    };
  };
}
