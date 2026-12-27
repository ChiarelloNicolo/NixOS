# AGENTS.md

## Instructions for Working on NixOS Configurations

### Core Principles
- **The stability of the system is the priority**
- Prefer flake-based solutions (`flake.nix`) for reproducibility, except when a program flake points to development version.
- Use `nixos` mcp server as much as possible. For example use it when looking for packages, NixOS options, Home Manager options, NixOS wiki information, etc...
- Verify all changes with `nix flake check`
- Test configurations locally with `nixos-rebuild dry-activate`
- Avoid running `nixos-rebuild switch` directly

### Verification Workflow
1. Use Nix CLI: `nix flake check`, `nix flake metadata`, `nix eval`
2. Run `nixos-rebuild dry-activate` to preview system changes
3. Test `home-manager` changes in a non-destructive way first

### Daily PC Configuration Guidelines
- Keep hardware configuration separate from user-specific settings
- Follow the dendritic pattern: every `.nix` file under `modules/` is a flake-parts module for one feature (see README.md)
- Use `home-manager` for dotfiles and user packages
- Pin dependencies via `flake.lock` for reproducibility
- Document non-obvious configurations with inline comments
- Test changes incrementally; avoid bulk rewrites

### Common Tasks
- **Update inputs**: `nix flake update` then verify with `nix flake check`
- **Debug issues**: Check `/var/log/` and use `systemctl status` for services
