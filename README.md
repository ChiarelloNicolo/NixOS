# NixOS

Flake-based NixOS configuration with the Noctalia desktop
(noctalia-greeter, Umbriel, Noctalia shell, Luciole).

## Layout

- `hosts/vm/`: QEMU/KVM guest (boot, hardware)
- `hosts/laptop/`: MSI GF63 Thin 11UC ([install guide](hosts/laptop/README.md))
- `modules/`: shared system modules
- `home/`: Home Manager configuration and Umbriel config

## Install in a VM

virt-manager: UEFI firmware without Secure Boot, VirtIO disk (60 GB or more, 16 GB go to swap), VirtIO video
with 3D acceleration, SPICE display with OpenGL and "Listen type: None".

disko asks for a passphrase for swap and one for root: use the same one.

From the NixOS live ISO (**this wipes `/dev/vda`**):

```bash
sudo -i
loadkeys it
export NIX_CONFIG="experimental-features = nix-command flakes"
nix-shell -p git
git clone https://github.com/ChiarelloNicolo/NixOS /tmp/cfg && cd /tmp/cfg

nix flake update
nix run github:nix-community/disko/latest -- --mode destroy,format,mount --flake .#vm
nixos-generate-config --no-filesystems --root /mnt --show-hardware-config \
  > hosts/vm/hardware-configuration.nix
git add .
nixos-install --flake .#vm
cp -r /tmp/cfg/. /mnt/etc/nixos/
reboot
```

Log in as `nick` with password `changeme`, then run `passwd`.

## Update

```bash
sudo nixos-rebuild switch --flake /etc/nixos#vm
```

## Keys

`Super` launcher, `Super+Return` terminal, `Super+B` browser, `Super+E` files,
`Super+Q` close, `Print` region screenshot, `Super+Escape` quit session.
