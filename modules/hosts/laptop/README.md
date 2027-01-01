# Laptop (MSI GF63 Thin 11UC)

How to reinstall the laptop, set up Secure Boot and TPM unlock, and check the hardware.
The host is called `laptop`, both in the flake and as hostname.

1. [Install](#1-install)
2. [First boot](#2-first-boot)
3. [Secure Boot](#3-secure-boot)
4. [TPM unlock](#4-tpm-unlock)
5. [Checks](#5-checks)

## 1. Install

**This erases the whole internal disk.** Before starting:

- [ ] Back up the personal files, including `~/.ssh`, `~/.gnupg` and
      `~/.local/share/keyrings`. Use an archive (`tar -czpf`), which keeps the permissions.
- [ ] Commit and push this repository: the installation clones it from GitHub.
- [ ] In the firmware: UEFI boot, Secure Boot **disabled** for now, TPM enabled.

Boot the NixOS live ISO, connect to the network (cable, or `nmtui` for Wi-Fi) and open a
terminal:

```bash
sudo -i
```

```bash
loadkeys it   # only needed on a text console
export NIX_CONFIG="experimental-features = nix-command flakes"
nix-shell -p git
```

```bash
git clone https://github.com/ChiarelloNicolo/NixOS /tmp/cfg && cd /tmp/cfg
lsblk                            # the internal disk must be /dev/nvme0n1
lspci -D | grep -E 'VGA|3D'      # 0000:00:02.0 Intel, 0000:01:00.0 NVIDIA
```

If they differ, correct `default.nix` (disk) or `graphics.nix` (GPU) before continuing.

**The next command wipes the disk.** It asks for a passphrase for swap and one for root:
use the same one.

```bash
nix run github:nix-community/disko/latest -- --mode destroy,format,mount --flake .#laptop
```

Choose the login password. It is asked only once, and **without this file nobody can log in**.
To restore an old keyring, choose the password it was created with, or it is not unlocked at
login.

```bash
mkdir -m 700 /mnt/persist/passwords
mkpasswd > /mnt/persist/passwords/nick
cat /mnt/persist/passwords/nick   # one line that starts with $y$
```

```bash
nixos-generate-config --no-filesystems --root /mnt --show-hardware-config \
  > modules/hosts/laptop/_hardware-configuration.nix
git add .
nixos-install --no-root-passwd --flake .#laptop
```

Copy the repository to its final place and reboot without the USB stick:

```bash
mkdir -p /mnt/persist/home/nick/Repos && cp -r /tmp/cfg /mnt/persist/home/nick/Repos/NixOS
nixos-enter --root /mnt -c 'chown -R nick:users /persist/home/nick'
reboot
```

## 2. First boot

Log in as `nick` and open a terminal (`Super+Return`).

Restore the personal files before opening the programs they belong to, and only into the
directories that are kept: anything else in the home is
[deleted at reboot](../../../README.md#impermanence).

The repository was cloned over HTTPS. Once the SSH keys are back, switch it to SSH, and
commit the hardware configuration if it changed:

```bash
cd ~/Repos/NixOS
git remote set-url origin git@github.com:ChiarelloNicolo/NixOS.git
git status
```

Virtual machines are disabled: uncomment `nixos.virtualisation` in `default.nix` to use them.
Their network is not started by default. Once, run:

```bash
virsh -c qemu:///system net-autostart default
virsh -c qemu:///system net-start default
```

## 3. Secure Boot

The boot loader is Limine. The installation creates new keys and signs it, so the keys must
be enrolled again after every reinstallation. Check first, because the installer does not
stop if signing fails:

```bash
sudo sbctl verify   # /boot/efi/limine/BOOTX64.EFI must be signed
```

**If it is not signed, do not continue**: run `nh os switch` and check again.
Kernels are not signed: Limine checks them by hash.

Reboot into the firmware (`systemctl reboot --firmware-setup`) and put Secure Boot in
**Setup Mode** (reset or delete the platform key; do not clear all keys). Boot NixOS, then:

```bash
sudo sbctl enroll-keys --microsoft   # keep --microsoft: the GPU firmware needs it
```

Reboot, enable Secure Boot in the firmware if needed, and check `bootctl status`. If the
firmware has an "Image Execution Policy", set it to deny unsigned images. Set a firmware
administrator password.

If the laptop doesn't start, disable Secure Boot in the firmware and check the signature
again.

## 4. TPM unlock

Only after Secure Boot is active, because the key is bound to its state (PCR 7).

```bash
for part in root swap; do
  dev=/dev/disk/by-partlabel/disk-main-$part
  sudo systemd-cryptenroll --recovery-key "$dev"   # write it down
  sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7 "$dev"
done
```

The passphrase keeps working. After a firmware update or a Secure Boot change the TPM may
refuse; enter the passphrase and enroll again with `--wipe-slot=tpm2`.

## 5. Checks

```bash
# NVIDIA off when idle: "suspended" (wait a few seconds first)
cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_status
nvidia-offload glxinfo -B          # nix shell nixpkgs#mesa-demos
systemctl status nvidia-powerd     # running; errors about "DC" are expected
upower -i /org/freedesktop/UPower/devices/battery_BAT1 | grep charge   # enabled, 70% / 80% (UPower defaults)
cat /sys/class/power_supply/BAT1/charge_control_end_threshold   # 80
powerprofilesctl get               # performance when plugged in
systemctl suspend                  # test with something open
systemctl hibernate                # same
```

Also try Wi-Fi, Bluetooth, sound, the external monitor and KDE Connect.

NixOS can go back to an earlier system from the boot menu, but not recover personal files:
keep regular backups of `/persist`, except `/persist/nix`.
