# NixOS

Flake-based NixOS configuration with the Noctalia desktop
(noctalia-greeter, Umbriel, Noctalia shell, Luciole).

## Layout

The repository follows the [dendritic pattern](https://github.com/mightyiam/dendritic):
every `.nix` file under `modules/` is a [flake-parts](https://flake.parts) module,
imported automatically by [import-tree](https://github.com/denful/import-tree).
A file holds one feature, with both its NixOS and Home Manager parts, in modules named
after the file (or after the directory, for `noctalia/` and `umbriel/`).

- `modules/flake/`: flake-parts setup, host definitions, feature groups, owner
  details, formatter
- `modules/base/`: features of every host, including the Limine boot loader with
  Secure Boot, grouped into `nixos.base` and `homeManager.base` by `default.nix`
- `modules/desktop/`: the desktop, grouped into `nixos.desktop` and `homeManager.desktop`
  by `default.nix`
- `modules/system/`: opt-in features (`disk`, `impermanence`, `virtualisation`, `vm-guest`)
- `modules/hosts/vm/`: QEMU/KVM guest, to test changes
- `modules/hosts/laptop/`: MSI GF63 Thin 11UC ([installation and hardware guide](modules/hosts/laptop/README.md))
- `scripts/`: encrypted backup, and preparation of a host for impermanence

To add a feature, create `<name>.nix`, defining `flake.modules.nixos.<name>` and/or
`flake.modules.homeManager.<name>`, and add `<name>` to the list in the `default.nix` of
its group, or to the imports of a host if it is in `modules/system/`. Files and
directories starting with `_` are not auto-imported.
Run `git add` on new files, or the flake will not see them.

Claude Code is set up in `CLAUDE.md`, `.mcp.json` (NixOS options and packages) and `.claude/`.

## Install in a VM

virt-manager: UEFI firmware (`OVMF_CODE.secboot` without enrolled keys, to try Secure
Boot), VirtIO disk (60 GB or more, 16 GB go to swap), VirtIO video with 3D acceleration,
SPICE display with OpenGL and "Listen type: None".

disko asks for a passphrase for swap and one for root: use the same one.

From the NixOS live ISO (**this wipes `/dev/vda`**):

```bash
sudo -i
loadkeys it
export NIX_CONFIG="experimental-features = nix-command flakes"
nix-shell -p git
git clone https://github.com/ChiarelloNicolo/NixOS /tmp/cfg && cd /tmp/cfg
sed -i '/nixos.impermanence/d' modules/hosts/vm/default.nix   # see below

nix run github:nix-community/disko/latest -- --mode destroy,format,mount --flake .#vm
nixos-generate-config --no-filesystems --root /mnt --show-hardware-config \
  > modules/hosts/vm/_hardware-configuration.nix
git add .
nixos-install --flake .#vm
mkdir -p /mnt/home/nick/Repos && cp -r /tmp/cfg /mnt/home/nick/Repos/NixOS
nixos-enter --root /mnt -c 'chown -R nick:users /home/nick'
reboot
```

Log in as `nick` with password `changeme`, then run `passwd`.

Impermanence is removed for the installation because it needs a password file, or nobody can
log in. To enable it again, see [Convert a host](#convert-a-host).

### Secure Boot in the VM

The boot loader is Limine, signed with keys created during installation. With the
firmware in Setup Mode (`bootctl status` shows `disabled (setup)`), enroll them:

```bash
sudo sbctl verify                    # /boot/efi/limine/BOOTX64.EFI must be signed
sudo sbctl enroll-keys --microsoft   # only if it is
```

Reboot and check `bootctl status`.

## Impermanence

With `nixos.impermanence`, enabled on both hosts, `/` is a tmpfs that starts empty at every
boot. The encrypted disk is mounted at `/persist`, and only the directories that the features
list in `persist.directories` (system) and `persist.home` (relative to the home) are mounted
back from it. `~/.cache` is kept on disk too, but files unused for 30 days are deleted.

To see what the next reboot will delete:

```bash
sudo find / -xdev -type f
```

### Convert a host

No reinstallation is needed: the partitions don't change. **Don't run disko**, it would wipe
the disk. To install a new host, install it without `nixos.impermanence` and then convert it.

1. Close the browser and the editor, then back up the home, the system state and the LUKS
   headers to one encrypted file in `~/Downloads`. Copy it to another device or to the cloud,
   and have the LUKS passphrase at hand:

   ```bash
   scripts/backup.sh
   ```

   It leaves out caches, ISO images, logs and the disks of virtual machines. The commands to
   restore it are at the top of the script.
2. Save the password hash in `/passwords/nick` and copy the files that move to another place.
   **Without the hash nobody can log in.** Do it last, with Claude Code closed:

   ```bash
   scripts/prepare-impermanence.sh
   ```

3. Add `nixos.impermanence` to the imports of the host, then install the new generation
   **for the next boot** and restart. `switch` can't replace a mounted root:

   ```bash
   sudo nixos-rebuild boot --flake .#<host>
   reboot
   ```

If something is missing, it is still in `/persist`, for example in `/persist/home/nick`. To go
back, choose the previous generation in the boot menu: it uses the disk as before.

### Change the password

`passwd` needs `sudo` and only lasts until the next reboot. Replace the hash and reboot:

```bash
sudo sh -c 'umask 077; mkpasswd > /persist/passwords/nick'
sudo cat /persist/passwords/nick   # one line that starts with $y$
```

At the next login the keyring asks for the old password once, then takes the new one.

## Update

```bash
nh os switch
```

Run it from any directory, without `sudo`, or use the `rebuild` alias. The host is the one
named like the machine, and the flake is expected in `~/Repos/NixOS`. Old generations are
deleted weekly, keeping the last 20 days and at least 5.

Without `nh`, run `sudo nixos-rebuild switch --flake .` from the repository root.

## Keys

`Super` launcher, `Super+Return` terminal, `Super+B` browser, `Super+E` files,
`Super+Q` close, `Ctrl+Shift+1` region screenshot, `Ctrl+Alt+Delete` quit session,
`Super+Shift+Escape` all key bindings.
