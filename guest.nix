{ lib, config, ... }:
let cfg = config.guest;
in {
  options = {
    guest.enable =
      lib.mkEnableOption "Enable guest services for virtual machines";
  };

  config = lib.mkIf cfg.enable {
    services.qemuGuest.enable = true;
    services.spice-vdagentd.enable = true;
  };
}
