# NixOS configuration

Personal flake for two hosts, both `x86_64-linux` on `nixos-unstable`:

- `laptop`: MSI GF63, the machine in daily use, where this repository is edited.
- `vm`: QEMU/KVM guest to test risky changes, such as boot and disk settings.

System stability comes first: make small changes, verify each one, and leave
activation to the user.

## Architecture (dendritic pattern)

Every `.nix` file under `modules/` is a **flake-parts module**, not a NixOS module.
`import-tree` imports them all, except paths containing `/_`. One file holds one
feature, with its NixOS and Home Manager parts together, in modules named after the file.
For example, `foo.nix`:

```nix
{ config, ... }: # flake-parts arguments
let
  inherit (config) owner;
in
{
  flake.modules.nixos.foo = { pkgs, ... }: { /* NixOS options */ };
  flake.modules.homeManager.foo = { pkgs, ... }: { /* Home Manager options */ };
}
```

- The files of a directory such as `noctalia/` or `umbriel/` share one module, named after
  the directory: definitions of the same name are merged.
- `modules/base/default.nix` and `modules/desktop/default.nix` list the features of the
  groups `base` (every host) and `desktop` (hosts that import `nixos.desktop`). Add the name
  of a new feature there, or it has no effect. One entry covers both its NixOS and Home
  Manager parts: `modules/flake/groups.nix` imports those that exist.
- Features in `modules/system/` (`disk`, `impermanence`, `virtualisation`, `vm-guest`) are opt-in: add
  `nixos.<name>` to the `imports` in `modules/hosts/<host>/default.nix`.
- On hosts with `nixos.impermanence` everything else is deleted at reboot, so a feature that
  keeps state lists it in `persist.directories` or `persist.home` (`modules/base/persist.nix`).
  Give the real `mode`, `user` and `group`: they are applied at every boot. Programs that
  replace a file by renaming need its whole directory listed.
- Host-only settings go in `modules/hosts/<host>/`, under
  `configurations.nixos.<host>.module`. A host can be split over several files.
- The outer `config` is flake-parts', the inner one is NixOS' or Home Manager's. Don't
  shadow the outer one if you still need it: bind what you use in a `let`, as above.
- There is no `specialArgs`. Flake inputs come from the outer `inputs` argument, user
  details from `config.owner` (`modules/flake/owner.nix`); don't hardcode `nick`.
- Import third-party modules in the feature that uses them (see `modules/system/disk.nix`).

## Rules

- `git add -N <file>` new files, or the flake doesn't see them.
- Never change `system.stateVersion` or `home.stateVersion`, not even to match the
  current release.
- `flake.lock` is updated weekly by a CI pull request. Don't run `nix flake update`
  or edit the lock unless asked.
- Take packages from nixpkgs. Add a flake input only if nixpkgs has no usable package or
  module, prefer a release tag to a development branch, and make it follow `nixpkgs`.
- `modules/system/disk.nix`, `modules/base/boot.nix` and the LUKS/TPM settings can make a
  machine unbootable or wipe it. Explain the effect and ask before changing them.
- The repository is public: no secrets, keys or password hashes.
- Comments explain why, not what. Most files start with a one-line summary.
- `python3` is installed, with PyGObject as its only extra library: use it for scripts and
  edits when it helps.
- Run `nix fmt` after editing `.nix` files.
- Update `README.md` when the layout, install steps or key bindings change.

## Looking up options and packages

Don't write option or package names from memory. Use the `nixos` MCP server to find
them (`source`: `nixos`, `home-manager`, `nixvim`; channel `unstable`). It can be newer
than `flake.lock`, so the locked flake has the final word:

```bash
nix eval --raw .#nixosConfigurations.laptop.options.services.openssh.enable.description
nix eval --json .#nixosConfigurations.laptop.config.home-manager.users.nick.programs.kitty.settings
```

## Verifying

Use the `verify` skill after every change to a `.nix` file or `flake.lock`. It evaluates
all hosts, builds `laptop`, and shows what changes against the running system.

Activation needs root and is the user's job. When a change is verified, give them the
commands to run from the repository root:

```bash
sudo nixos-rebuild dry-activate --flake .#<host>   # preview the services affected
sudo nixos-rebuild switch --flake .#<host>
```
