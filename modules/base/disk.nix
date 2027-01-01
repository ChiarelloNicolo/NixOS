# Impermanent layout: `/` is a tmpfs, and the disk (GPT: unencrypted ESP, LUKS2 swap, LUKS2
# ext4) is mounted at /persist. What is kept from it is listed in impermanence.nix.
# WARNING: installing with this layout wipes the target device.
{ inputs, ... }:

{
  flake.modules.nixos.disk =
    { config, lib, ... }:
    let
      # /mnt, where the installer mounts everything.
      target = config.disko.rootMountPoint;
      bindFromDisk = path: {
        fsType = "none";
        device = "/persist${path}";
        mountOptions = [ "bind" ];
      };
    in
    {
      imports = [ inputs.disko.nixosModules.disko ];

      disko.devices = {
        nodev = {
          "/" = {
            fsType = "tmpfs";
            mountOptions = [
              "mode=0755"
              "size=4G"
            ];
          };
          "/nix" = bindFromDisk "/nix";
          # Not through Preservation: its tmpfiles rules would replace the ones of systemd,
          # which delete old files.
          "/tmp" = bindFromDisk "/tmp";
          "/var/tmp" = bindFromDisk "/var/tmp";
        };

        disk.main = {
          type = "disk";
          # Override per host.
          device = lib.mkDefault "/dev/vda";
          content = {
            type = "gpt";
            partitions = {
              ESP = {
                size = "1G";
                type = "EF00";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  mountpoint = "/boot";
                  mountOptions = [ "umask=0077" ];
                };
              };
              # Encrypted swap, also the hibernation target.
              # On real hardware make it at least as large as the RAM.
              swap = {
                size = "16G";
                content = {
                  type = "luks";
                  name = "cryptswap";
                  settings.allowDiscards = true;
                  content = {
                    type = "swap";
                    resumeDevice = true;
                  };
                };
              };
              root = {
                size = "100%";
                content = {
                  type = "luks";
                  name = "cryptroot";
                  settings.allowDiscards = true;
                  content = {
                    type = "filesystem";
                    format = "ext4";
                    mountpoint = "/persist";
                    mountOptions = [ "noatime" ];
                    # Only for the installation: the sources of the mounts above, and the
                    # Secure Boot keys, which it creates and would lose with the tmpfs.
                    postMountHook = ''
                      mkdir -p ${target}/persist/{nix,var/lib/sbctl} ${target}/var/lib/sbctl
                      mkdir -p -m 1777 ${target}/persist/tmp ${target}/persist/var/tmp
                      if ! mountpoint -q ${target}/var/lib/sbctl; then
                        mount --bind ${target}/persist/var/lib/sbctl ${target}/var/lib/sbctl
                      fi
                    '';
                  };
                };
              };
            };
          };
        };
      };

      fileSystems."/persist".neededForBoot = true;
    };
}
