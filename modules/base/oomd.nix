# Out-of-memory handling with systemd-oomd.
{
  flake.modules.nixos.oomd = {
    # The daemon runs by default, but kills nothing until some slices opt in. User
    # slices only, so that it never picks a system service.
    systemd.oomd.enableUserSlices = true;
  };
}
