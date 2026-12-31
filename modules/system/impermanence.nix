# Root on tmpfs: only what the features list in `persist` survives a reboot.
# The disk keeps the layout of disk.nix, but its root file system is mounted at /persist.
# See README.md before enabling it on a host: without the password file, nobody can log in.
{ config, inputs, ... }:

let
  inherit (config) owner;
  storage = "/persist";
in
{
  flake.modules.nixos.impermanence =
    {
      config,
      lib,
      options,
      ...
    }:
    let
      bindFromStorage = path: {
        device = "${storage}${path}";
        fsType = "none";
        options = [ "bind" ];
      };
    in
    {
      imports = [ inputs.preservation.nixosModules.preservation ];

      disko.devices.disk.main.content.partitions.root.content.content.mountpoint = lib.mkForce storage;

      fileSystems = {
        "/" = {
          device = "tmpfs";
          fsType = "tmpfs";
          options = [
            "mode=0755"
            "size=4G"
          ];
        };
        ${storage}.neededForBoot = true;
        "/nix" = bindFromStorage "/nix";
        # Not through Preservation: its tmpfiles rules would replace the ones of systemd,
        # which delete old files.
        "/tmp" = bindFromStorage "/tmp";
        "/var/tmp" = bindFromStorage "/var/tmp";
      };

      persist = {
        directories = [
          "/var/lib/systemd"
          "/var/log"
        ];
        # On disk only to save RAM, see the cleanup below.
        home = [ ".cache" ];
      };

      preservation = {
        enable = true;
        preserveAt.${storage} = {
          directories = config.persist.directories ++ [
            # Read by the activation script, which runs in the initrd.
            {
              directory = "/var/lib/nixos";
              inInitrd = true;
            }
          ];
          files = [
            {
              file = "/etc/machine-id";
              inInitrd = true;
            }
          ];
          users.${owner.username} = {
            directories = config.persist.home;
            commonMountOptions = [
              # Otherwise every directory shows up as a drive in the file manager.
              "x-gvfs-hide"
              # Allows the trash, off by default on bind mounts. Every directory has its
              # own, in .Trash-1000, because files can't be moved between mounts.
              "x-gvfs-trash"
            ];
          };
        };
      };

      # Would try to write the machine ID, which is already on disk, and fail.
      systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];

      systemd.tmpfiles.settings.preservation."/home/${owner.username}/.cache".d.age = "30d";

      # passwd replaces /etc/shadow, so the file cannot be a mount. The hash stays out of
      # this repository, which is public.
      users = {
        mutableUsers = false;
        users.${owner.username} = {
          initialPassword = lib.mkForce null;
          hashedPasswordFile = "${storage}/passwords/${owner.username}";
        };
      };

      # Its default is a file in /var/lib. Without it, logs are never old enough to rotate.
      services.logrotate.extraArgs = [
        "--state"
        "/var/log/logrotate.status"
      ];

      # sudo forgets that it has already shown it.
      security.sudo.extraConfig = "Defaults lecture = never";

      services.openssh.hostKeys = map (key: key // { path = "${storage}${key.path}"; }) (
        options.services.openssh.hostKeys.default
      );

      # These programs replace their files too, so they must be in a persistent directory.
      home-manager.users.${owner.username} =
        { config, ... }:
        {
          programs.zsh.history.path = "${config.xdg.stateHome}/zsh/history";
          home.sessionVariables.CLAUDE_CONFIG_DIR = "${config.home.homeDirectory}/.claude";
        };
    };
}
