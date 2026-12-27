#!/usr/bin/env bash
# After Claude edits a .nix file: report syntax errors, and new files that git
# (and therefore the flake) doesn't know about. Exit code 2 shows stderr to Claude.
set -u

file=$(jq -r '.tool_input.file_path // empty')
[[ $file == *.nix && -f $file ]] || exit 0

if ! errors=$(nix-instantiate --parse "$file" 2>&1 >/dev/null); then
  printf 'Syntax error in %s:\n%s\n' "$file" "$errors" >&2
  exit 2
fi

dir=$(dirname "$file")
if git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1 &&
  ! git -C "$dir" ls-files --error-unmatch -- "$file" >/dev/null 2>&1; then
  echo "$file is not tracked by git, so the flake can't see it. Run: git add -N '$file'" >&2
  exit 2
fi
