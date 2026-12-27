---
name: verify
description: Verify this NixOS flake after a change - evaluate all hosts, build one, and compare it with the running system. Use after editing any .nix file or flake.lock, and before saying a change is done or committing it.
argument-hint: "[host]"
---

From the repository root, run:

```bash
.claude/skills/verify/scripts/verify.sh [host]
```

Without `host` it builds the machine it runs on. All hosts are evaluated in any case.
Nothing is activated. A build that downloads a lot can take longer than the Bash
timeout: run it in the background then.

- **Changes only for the other host**: evaluation is normally enough. Building `laptop`
  from the VM downloads over 1 GB, so ask first.
- **Evaluation error**: read the last lines first, then add `--show-trace` to
  `nix flake check --no-build`. For an unknown option, look it up with the `nixos` MCP
  server; for a missing file, check that git tracks it.
- **Build failure**: `nix log <drv>`. If a package is broken in the locked nixpkgs, say
  so; don't work around it by updating the lock.
- **Package changes**: check that they match the request, and mention anything
  unexpected. No output means that package versions didn't change; configuration files
  still may have.

`warning: unknown flake output 'modules'` is expected.

Then report what was evaluated and built, and give the user the `dry-activate` and
`switch` commands from CLAUDE.md. Building doesn't prove that services start or that
the hardware works: say what they should check after switching.
