# Virtual machine guest services (QEMU, SPICE).
{
  flake.modules.nixos.vm-guest.services = {
    qemuGuest.enable = true;
    spice-vdagentd.enable = true;
    spice-webdavd.enable = true;
    spice-autorandr.enable = true;
  };
}
