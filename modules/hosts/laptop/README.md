# Laptop installation guide (MSI GF63 Thin 11UC)

From CachyOS to NixOS, in order. **Step 4 erases the whole internal disk, including
CachyOS.** The host is called `laptop`, both in the flake and as hostname.

The backup goes to a Windows PC over the network, and the installation is run from that PC
over SSH, to copy and paste the commands. Both computers must be on the same network; guest
and public networks often block connections between devices. `LAPTOP-IP` is the address of
the laptop, which can change after a reboot.

1. [Back up](#1-back-up)
2. [Prepare](#2-prepare)
3. [Start the live ISO](#3-start-the-live-iso)
4. [Install](#4-install)
5. [First boot](#5-first-boot)
6. [Restore the backup](#6-restore-the-backup)
7. [Set up the repository](#7-set-up-the-repository)
8. [Secure Boot](#8-secure-boot)
9. [TPM unlock](#9-tpm-unlock)
10. [Checks](#10-checks)

## 1. Back up

**On CachyOS**, close Firefox, VS Code and Claude Code, then create the archive (about
300 MB):

```bash
tar -czpf ~/home.tar.gz -C ~ \
  --exclude=Pictures/Wallpapers/noctalia-wallpaper.png \
  .ssh .gnupg .local/share/keyrings \
  .config/mozilla .config/Code .config/kdeconnect .config/luciole/settings.toml \
  .claude .claude.json .zsh_history \
  Documents Pictures
```

- A "socket ignored" message is harmless.
- The excluded wallpaper is installed by Home Manager.
- Add any other personal files, such as `Downloads`. The settings of Rider, no longer
  installed, are in `.var/app/com.jetbrains.Rider`.
- Don't copy the files one by one instead: Windows disks lose their permissions, which SSH
  keys need.

Turn on SSH for the copy:

```bash
sha256sum ~/home.tar.gz
sudo ufw allow 22/tcp
sudo systemctl start sshd
ip -4 addr show wlan0   # LAPTOP-IP
```

**On Windows**, in PowerShell:

```powershell
scp nick@LAPTOP-IP:home.tar.gz .
Get-FileHash home.tar.gz     # must match sha256sum (upper or lower case)
tar -tzf home.tar.gz         # must list the files
```

- [ ] Extract it to a temporary folder and open a few files, then delete that folder.

**Back on CachyOS**, turn SSH off:

```bash
sudo systemctl stop sshd
sudo ufw delete allow 22/tcp
```

The archive contains SSH keys, browser logins and the keyring: don't leave it unprotected on
a shared PC. After step 4 the PC has the only copy. For a second one in the cloud, encrypt
it first with `gpg -c ~/home.tar.gz`.

Not in the backup:

- [ ] Note down the Wi-Fi passwords.
- Bluetooth devices have to be paired again; the Epson ET-2870 may have to be added again.
- VS Code extensions (Python, Remote SSH) have to be installed again.
- The NixOS virtual machine (about 27 GB) is lost. It can be recreated from this repository.

## 2. Prepare

- [ ] Commit and push everything in this repository: the installation clones it from GitHub.
- [ ] Don't merge a `flake.lock` update now. The laptop configuration was built with the
      current one; update after installing.
- [ ] Write the NixOS ISO to the USB stick.
- [ ] Open this guide on the Windows PC.
- [ ] In the firmware: UEFI boot, Secure Boot **disabled** for now, TPM enabled.

## 3. Start the live ISO

**On the laptop**, boot from the USB stick, connect to the network (cable, or `nmtui` for
Wi-Fi) and open a terminal. The SSH server is already running and only needs a password:

```bash
sudo loadkeys it   # only needed on a text console
passwd             # temporary password of the live user "nixos"
ip -4 addr         # LAPTOP-IP
```

**On Windows**, connect and start `tmux`, so that a lost connection doesn't stop the
installation:

```powershell
ssh nixos@LAPTOP-IP
```

```bash
nix-shell -p tmux --run tmux
```

If the connection is lost, connect again and run `nix-shell -p tmux --run "tmux attach"`.

All the commands from here to the reboot are run in this session:

```bash
sudo -i
```

```bash
export NIX_CONFIG="experimental-features = nix-command flakes"
nix-shell -p git
```

```bash
git clone https://github.com/ChiarelloNicolo/NixOS /tmp/cfg && cd /tmp/cfg
```

Compare the hardware with the configuration:

```bash
lsblk                            # the internal disk must be /dev/nvme0n1
lspci -D | grep -E 'VGA|3D'      # 0000:00:02.0 Intel, 0000:01:00.0 NVIDIA
```

If they differ, correct `default.nix` (disk) or `graphics.nix` (GPU) before continuing.

## 4. Install

- [ ] `home.tar.gz` is on the PC and has been checked.

**The first command wipes the disk.** It asks for a passphrase for swap and one for root:
use the same one. It is chosen on the PC's keyboard but typed on the laptop's Italian one at
every boot: if the layouts differ, use only characters that are easy to find on both.

```bash
nix run github:nix-community/disko/latest -- --mode destroy,format,mount --flake .#laptop
```

```bash
nixos-generate-config --no-filesystems --root /mnt --show-hardware-config \
  > modules/hosts/laptop/_hardware-configuration.nix
git add .
nixos-install --flake .#laptop
```

The system takes about 14 GiB. Then copy the repository to its final place:

```bash
mkdir -p /mnt/home/nick/Repos && cp -r /tmp/cfg /mnt/home/nick/Repos/NixOS
```

Copy the backup now, because the installed laptop has no SSH server. In a **second
PowerShell window**, from the folder of the archive:

```powershell
scp home.tar.gz nixos@LAPTOP-IP:/tmp/
```

Back in the SSH session:

```bash
cp /tmp/home.tar.gz /mnt/home/nick/
sha256sum /mnt/home/nick/home.tar.gz   # same as in step 1
nixos-enter --root /mnt -c 'chown -R nick:users /home/nick'
reboot
```

Remove the USB stick. From here on, work on the laptop.

## 5. First boot

Log in as `nick` with password `changeme`, open a terminal (`Super+Return`) and run:

```bash
passwd
```

Choose the **same login password as on CachyOS**, or the restored keyring is not unlocked
at login. Then connect to the network.

## 6. Restore the backup

Before opening Firefox, VS Code or Claude Code:

```bash
tar -xzpf ~/home.tar.gz -C ~
```

Restore only this and not the whole old `~/.config`: Home Manager does not overwrite files
it finds in the place of its own. Reboot, so that the keyring is read again. This guide can
now be opened in Firefox on the laptop.

Claude Code finds its history and memory because the repository is in the same place as
before, `~/Repos/NixOS`.

When everything is there, delete the archive on the laptop (`rm ~/home.tar.gz`) and, once
there is another backup, on the PC.

The network of the virtual machines is not started by default. Once, run:

```bash
virsh -c qemu:///system net-autostart default
virsh -c qemu:///system net-start default
```

## 7. Set up the repository

The hardware configuration on GitHub is a placeholder. The repository was cloned over
HTTPS: switch it to SSH, then commit the generated file and push it.

```bash
cd ~/Repos/NixOS
git remote set-url origin git@github.com:ChiarelloNicolo/NixOS.git
git add modules/hosts/laptop/_hardware-configuration.nix
git commit -m "Add the hardware configuration of the laptop"
git push
```

Link the flake to the place where `nixos-rebuild` looks for it:

```bash
sudo mkdir -p /etc/nixos
sudo ln -s ~/Repos/NixOS/flake.nix /etc/nixos/flake.nix
```

From now on `sudo nixos-rebuild switch` is enough, without `--flake`: it picks the host
named like the machine.

## 8. Secure Boot

The boot loader is Limine. The installation created the keys and signed it. Check, because
the installer does not stop if signing fails:

```bash
sudo sbctl verify   # /boot/efi/limine/BOOTX64.EFI must be signed
```

**If it is not signed, do not continue**: run `sudo nixos-rebuild switch` and check again.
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

## 9. TPM unlock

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

## 10. Checks

```bash
# NVIDIA off when idle: "suspended" (wait a few seconds first)
cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_status
nvidia-offload glxinfo -B          # nix shell nixpkgs#mesa-demos
systemctl status nvidia-powerd     # running; errors about "DC" are expected
upower -i /org/freedesktop/UPower/devices/battery_BAT1 | grep charge   # enabled, 75% / 80%
cat /sys/class/power_supply/BAT1/charge_control_end_threshold   # 80
powerprofilesctl get               # performance when plugged in
systemctl suspend                  # test with something open
systemctl hibernate                # same
```

Also try Wi-Fi, Bluetooth, sound, the external monitor, printing and KDE Connect.

There are no snapshots as with Snapper on CachyOS: NixOS can go back to an earlier system
from the boot menu, but not recover personal files. Set up regular backups of `/home`.
