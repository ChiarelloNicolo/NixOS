{
  flake.modules.nixos.audio = {
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };
    security.rtkit.enable = true;
    # Volume levels and default devices.
    persist.home = [ ".local/state/wireplumber" ];
  };
}
