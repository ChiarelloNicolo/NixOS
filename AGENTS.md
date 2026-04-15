# AGENTS.md

## Instructions for Working on NixOS Configurations

### Core Principles
- **Always use flake-based solutions** (`flake.nix`) for reproducibility
- Verify all changes with `nix flake check` before commits
- Test configurations locally with `nixos-rebuild switch` or `home-manager switch`

### Verification Workflow
1. Use Nix CLI: `nix flake check`, `nix flake metadata`, `nix eval`
2. Use Nix MCP server when available for automated validation
3. Run `nixos-rebuild dry-activate` to preview system changes
4. Test `home-manager` changes in a non-destructive way first

### Daily PC Configuration Guidelines
- Keep hardware configuration separate from user-specific settings
- Use `home-manager` for dotfiles and user packages
- Pin dependencies via `flake.lock` for reproducibility
- Document non-obvious configurations with inline comments
- Test changes incrementally; avoid bulk rewrites

### Common Tasks
- **Add package**: Modify relevant `packages` list in flake and run `nixos-rebuild switch`
- **Update inputs**: `nix flake update` then verify with `nix flake check`
- **Debug issues**: Check `/var/log/` and use `systemctl status` for services