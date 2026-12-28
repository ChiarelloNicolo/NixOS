# To do

Laptop migration from CachyOS. The full steps are in the
[install guide](modules/hosts/laptop/README.md).

## Before installing

- [ ] Decide on `LC_TIME` in `modules/base/locale.nix`: it is `it_IT.UTF-8`, CachyOS
      uses `en_GB.UTF-8`.
- [ ] Back up everything listed in the install guide to another disk, and open a few
      files from it to check. Include `/var/lib/libvirt/images` to keep the VM.
- [ ] Have a second device at hand with the install guide open on GitHub.
- [ ] Turn Secure Boot off in the firmware. After installing, check that Limine is
      signed (`sudo sbctl verify`) before enrolling the keys.

## After the first boot

- [ ] Commit and push the generated `modules/hosts/laptop/_hardware-configuration.nix`:
      the one in the repository is a placeholder.
