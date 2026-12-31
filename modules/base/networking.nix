{
  flake.modules.nixos.networking = {
    networking = {
      networkmanager.enable = true;
      # Enabled by NetworkManager, but only useful with a mobile broadband modem.
      modemmanager.enable = false;
    };
    persist.directories = [
      {
        directory = "/etc/NetworkManager/system-connections";
        mode = "0700";
      }
      "/var/lib/NetworkManager"
    ];
  };
}
