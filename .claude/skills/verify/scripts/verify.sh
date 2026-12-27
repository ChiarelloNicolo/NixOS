#!/usr/bin/env bash
# Evaluate every host, build one (default: this machine) and compare it with the
# running system. Changes nothing on the system.
set -euo pipefail
cd "$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"

current=$(</proc/sys/kernel/hostname)
# The laptop is called `laptop` in the flake.
if [[ $current == nick-laptop ]]; then current=laptop; fi
host=${1:-$current}

untracked=$(git ls-files --others --exclude-standard -- '*.nix')
if [[ -n $untracked ]]; then
  printf 'Not tracked by git, so invisible to the flake (git add -N):\n%s\n' "$untracked" >&2
  exit 1
fi

echo "== Evaluating all hosts"
nix flake check --no-build --no-update-lock-file

echo "== Building $host"
system=$(nix build --no-link --print-out-paths --no-update-lock-file \
  ".#nixosConfigurations.$host.config.system.build.toplevel")
echo "$system"

if [[ $host != "$current" ]]; then
  echo "== $host is not this machine: no comparison"
elif [[ $system == "$(readlink -f /run/current-system)" ]]; then
  echo "== Identical to the running system"
else
  echo "== Package changes against the running system"
  nix store diff-closures /run/current-system "$system"
fi
