{
  lib,
  config,
  ...
}:
with lib; let
  cfg = config.guest;
in {
  options.guest = {
    enable = mkEnableOption "Enable Virtual Machine guest services (qemu, spice)";
  };

  config = mkIf cfg.enable {
    services = {
      qemuGuest.enable = true;
      spice-vdagentd.enable = true;
      spice-webdavd.enable = true;
      spice-autorandr.enable = true;
    };
  };
}