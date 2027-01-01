#!/usr/bin/env bash
# Backs up the home and the system state to one encrypted file, safe to upload.
#
# Run it as your user, not with sudo:  scripts/backup.sh [output directory]
#
# List:     age -d FILE | zstd -d | tar -tv
# Restore:  age -d FILE | zstd -d | sudo tar -xp --numeric-owner -C DIRECTORY
# (`nix shell nixpkgs#age nixpkgs#zstd` on another machine)
set -euo pipefail

die() {
  echo "error: $*" >&2
  exit 1
}

[ "$(id -u)" != 0 ] || die "run it without sudo, it asks for root when needed"
out_dir=$(realpath "${1:-$HOME/Downloads}")
[ -d "$out_dir" ] || die "$out_dir is not a directory"
home=${HOME#/}
out="$out_dir/$(uname -n)-backup-$(date +%Y%m%d-%H%M%S).tar.zst.age"

# Their databases could be copied half-written.
if pgrep -u "$(id -u)" -lx '\.?(firefox|code|keepassxc)(-wrap.*)?' 2>/dev/null; then
  die "close the programs above first"
fi

age=$(nix build --no-link --print-out-paths 'nixpkgs#age^out')/bin/age

sudo -v
tmp=$(sudo mktemp -d /run/backup.XXXXXX) # in RAM, readable only by root
cleanup() {
  sudo rm -rf "$tmp"
  rm -f "$out.partial"
}
trap cleanup EXIT

# A damaged LUKS header makes the whole disk unreadable, even with the passphrase.
sudo mkdir "$tmp/disk"
for name in root swap; do
  sudo cryptsetup luksHeaderBackup "/dev/disk/by-partlabel/disk-main-$name" \
    --header-backup-file "$tmp/disk/luks-header-$name.img"
done
disk=$(lsblk -no PKNAME "$(realpath /dev/disk/by-partlabel/disk-main-root)" | head -n 1)
sudo sfdisk --dump "/dev/$disk" | sudo tee "$tmp/disk/partitions.sfdisk" >/dev/null

paths=(etc root var/lib "$home")
[ ! -d /passwords ] || paths+=(passwords)

# Left out: what can be downloaded or built again, and the disks of the virtual machines.
excludes=(
  "$home/.gvfs"
  "$home/.cache"
  "$home/.config/Code/*Cache*"
  "$home/.config/Code/logs"
  "$home/Downloads/*.iso"
  "$home/Downloads/*-backup-*.tar.zst.age*"
  "${out_dir#/}/*-backup-*.tar.zst.age*"
  "var/lib/libvirt/images"
  "var/lib/systemd/coredump"
)

echo
echo "Choose the passphrase of the backup. Keep it somewhere other than this laptop:"
echo "without it the backup is useless."
set +e
sudo tar --create --numeric-owner --acls --xattrs --sparse \
  --anchored --wildcards --no-wildcards-match-slash "${excludes[@]/#/--exclude=}" \
  --warning=no-file-ignored \
  -C / "${paths[@]}" -C "$tmp" disk |
  zstd -T0 -q |
  "$age" -p -o "$out.partial"
status=("${PIPESTATUS[@]}")
set -e
# 1: a file changed while it was read, normal on a running system.
[ "${status[0]}" -le 1 ] || die "tar failed"
[ "${status[1]}${status[2]}" = 00 ] || die "compression or encryption failed"

echo
echo "Checking the backup: type the passphrase again."
list=$("$age" -d "$out.partial" | zstd -dc | tar -t) || die "the backup can't be read back"
for path in disk/luks-header-root.img disk/luks-header-swap.img disk/partitions.sfdisk \
  etc/shadow etc/machine-id var/lib/sbctl/ var/lib/nixos/uid-map "$home/.ssh/"; do
  grep -qxF "$path" <<<"$list" || die "$path is missing from the backup"
done

mv "$out.partial" "$out"
echo
echo "Done: $(wc -l <<<"$list") files and directories, $(du -h "$out" | cut -f1)"
echo "$out"
echo "SHA-256: $(sha256sum "$out" | cut -d' ' -f1)"
