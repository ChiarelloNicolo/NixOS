# Laptop (MSI GF63 Thin 11UC)

**Installing erases the whole internal disk, including CachyOS.** Back up first:

- `~/.ssh`, `~/.gnupg`, `~/.local/share/keyrings`
- `~/.config/mozilla` (Firefox profile), `~/.config/Code`, `~/.config/kdeconnect`
  (phone pairing), `~/.config/luciole/settings.toml`
- `~/.claude`, `~/.claude.json`, `~/.zsh_history`
- `~/Documents`, `~/Pictures` and any other personal files
- Optional: virtual machines (`/var/lib/libvirt/images`, and their definitions with
  `virsh -c qemu:///system dumpxml <name>`). Add `/var/lib/libvirt/qemu/nvram` to keep
  their Secure Boot keys

Use a `tar` archive or a Linux filesystem: exFAT and FAT lose the file permissions,
which SSH keys need. Note down the Wi-Fi passwords. Bluetooth devices have to be paired
again, and the printer may have to be added again.

After installing, restore only these and not the whole `~/.config`: Home Manager
does not overwrite files it finds in the place of its own.

Claude Code ties its history and memory to the path of the repository. To keep them, move
it from `~/NixOS` to the old path, `~/Repos/NixOS`, and use that path in the commands below.

## 1. Before you start

- Note the GPU addresses: `lspci -D | grep -E 'VGA|3D'`. `00:02.0` and `01:00.0`
  are assumed in `graphics.nix`.
- In the firmware: UEFI boot, Secure Boot **disabled** for now, TPM enabled.

## 2. Install (NixOS live ISO)

```bash
sudo -i
loadkeys it
export NIX_CONFIG="experimental-features = nix-command flakes"
nix-shell -p git
git clone https://github.com/ChiarelloNicolo/NixOS /tmp/cfg && cd /tmp/cfg

lsblk   # the internal disk must be /dev/nvme0n1
nix run github:nix-community/disko/latest -- --mode destroy,format,mount --flake .#laptop
nixos-generate-config --no-filesystems --root /mnt --show-hardware-config \
  > modules/hosts/laptop/_hardware-configuration.nix
git add .
nixos-install --flake .#laptop
mkdir -p /mnt/home/nick && cp -r /tmp/cfg /mnt/home/nick/NixOS
nixos-enter --root /mnt -c 'chown -R nick:users /home/nick'
reboot
```

The packages are those of `flake.lock`, already tested; update after installing.
The host is `laptop` in the flake, its hostname is `nick-laptop`.

Use the same passphrase for swap and root. Log in as `nick` / `changeme` and run
`passwd` immediately. Choose the same login password as on CachyOS, or the restored
keyring is not unlocked at login.

The repository was cloned over HTTPS. To push with the SSH key, restore `~/.ssh` and run:

```bash
git -C ~/NixOS remote set-url origin git@github.com:ChiarelloNicolo/NixOS.git
```

## 3. Secure Boot

The boot loader is Limine. The installation created the keys and signed it. Check, because the installer
does not stop if signing fails:

```bash
sudo sbctl verify   # /boot/efi/limine/BOOTX64.EFI must be signed
```

If it is not, do not continue: run `sudo nixos-rebuild switch --flake ~/NixOS#laptop`
and check again. Kernels are not signed: Limine checks them by hash.

Reboot into the firmware (`systemctl reboot --firmware-setup`) and put Secure
Boot in **Setup Mode** (reset or delete the platform key; do not clear all keys).
Boot NixOS, then:

```bash
sudo sbctl enroll-keys --microsoft   # keep --microsoft: the GPU firmware needs it
```

Reboot, enable Secure Boot in the firmware if needed, and check `bootctl status`.
If the firmware has an "Image Execution Policy", set it to deny unsigned images.
Set a firmware administrator password.

## 4. TPM unlock

Only after Secure Boot is active, because the key is bound to its state (PCR 7).

```bash
for part in root swap; do
  dev=/dev/disk/by-partlabel/disk-main-$part
  sudo systemd-cryptenroll --recovery-key "$dev"   # write it down
  sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 "$dev"
done
```

The passphrase keeps working. After a firmware update or a Secure Boot change the
TPM may refuse; enter the passphrase and enroll again with `--wipe-slot=tpm2`.

## 5. Checks

```bash
# NVIDIA off when idle: "suspended" (wait a few seconds first)
cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_status
nvidia-offload glxinfo -B          # nix shell nixpkgs#mesa-demos
systemctl status nvidia-powerd     # running; errors about "DC" are expected
upower -i /org/freedesktop/UPower/devices/battery_BAT1 | grep charge   # enabled, 75% / 80%
cat /sys/class/power_supply/BAT1/charge_control_end_threshold   # 80
powerprofilesctl get
systemctl hibernate                # test with something open
```

The virtual machine network is not started by default. Once, run:

```bash
virsh -c qemu:///system net-autostart default
virsh -c qemu:///system net-start default
```
