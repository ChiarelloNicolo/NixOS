# To do

Laptop migration from CachyOS. The full steps are in the
[install guide](modules/hosts/laptop/README.md).

## Before installing

- [ ] Decide on `LC_TIME` in `modules/base/locale.nix`: it is `it_IT.UTF-8`, CachyOS
      uses `en_GB.UTF-8`.
- [ ] Back up everything listed in the install guide to another disk, and open a few
      files from it to check. Use `tar` or a Linux filesystem, not exFAT. Include
      `/var/lib/libvirt/images` and `/var/lib/libvirt/qemu/nvram` to keep the VM.
- [ ] Note down the Wi-Fi passwords.
- [ ] Have a second device at hand with the install guide open on GitHub.
- [ ] Turn Secure Boot off in the firmware. After installing, check that Limine is
      signed (`sudo sbctl verify`) before enrolling the keys.

## After the first boot

- [ ] Set the same login password as on CachyOS, so that the restored keyring unlocks.
- [ ] Restore the backup, then switch the git remote to SSH (see the guide).
- [ ] Move the repository to `~/Repos/NixOS` to keep the Claude Code history and memory.
- [ ] Commit and push the generated `modules/hosts/laptop/_hardware-configuration.nix`:
      the one in the repository is a placeholder.
