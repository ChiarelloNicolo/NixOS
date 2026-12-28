# Hybrid graphics: Intel drives the desktop, NVIDIA renders on demand
# (`nvidia-offload <program>`) and powers off when idle.
{
  configurations.nixos.laptop.module =
    { pkgs, ... }:
    {
      hardware.graphics = {
        enable32Bit = true;
        extraPackages = with pkgs; [
          intel-media-driver
          vpl-gpu-rt
        ];
      };

      services.xserver.videoDrivers = [
        "modesetting"
        "nvidia"
      ];

      hardware.nvidia = {
        open = true;

        powerManagement = {
          enable = true; # keep video memory across suspend and hibernation
          finegrained = true; # runtime D3: power the GPU off when unused
        };

        # nvidia-powerd: raises the GPU power limit (35 to 40 W) when the CPU leaves room.
        dynamicBoost.enable = true;

        prime = {
          offload = {
            enable = true;
            enableOffloadCmd = true;
          };
          # Check with: lspci -D | grep -E 'VGA|3D'
          intelBusId = "PCI:0:2:0";
          nvidiaBusId = "PCI:1:0:0";
        };
      };

      # Hardware video decoding on the Intel GPU, so videos don't wake NVIDIA.
      environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

      # Lets desktop launchers start a program on the NVIDIA GPU.
      services.switcherooControl.enable = true;
    };
}
