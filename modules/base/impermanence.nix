# `/` starts empty at every boot (see disk.nix): only what the features list in `persist`
# is kept, mounted from the disk by Preservation.
{
  config,
  inputs,
  lib,
  ...
}:

let
  inherit (config) owner;

  # A path, or an attribute set with `directory` and its `mode`, `user` or `group`. These are
  # applied at every boot (0755 by default), so private directories must set their mode.
  paths =
    description:
    lib.mkOption {
      type = with lib.types; listOf (either str (attrsOf str));
      default = [ ];
      inherit description;
    };
in
{
  flake.modules.nixos.impermanence =
    { config, options, ... }:
    {
      imports = [ inputs.preservation.nixosModules.preservation ];

      options.persist = {
        directories = paths "System directories to keep, as absolute paths.";
        home = paths "Directories to keep in the owner's home, relative to it.";
      };

      config = {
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
          preserveAt."/persist" = {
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

        # Its default is a file in /var/lib. Without it, logs are never old enough to rotate.
        services.logrotate.extraArgs = [
          "--state"
          "/var/log/logrotate.status"
        ];

        # sudo forgets that it has already shown it.
        security.sudo.extraConfig = "Defaults lecture = never";

        services.openssh.hostKeys = map (key: key // { path = "/persist${key.path}"; }) (
          options.services.openssh.hostKeys.default
        );
      };
    };
}
