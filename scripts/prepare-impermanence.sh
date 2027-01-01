#!/usr/bin/env bash
# Prepares a host for nixos.impermanence: saves the password hash and copies the files
# that change place. The originals stay where they are, so the current system still works.
#
# Run it as your user, not with sudo, as the last thing before `nixos-rebuild boot`.
# It can be repeated.
set -euo pipefail

die() {
  echo "error: $*" >&2
  exit 1
}

[ "$(id -u)" != 0 ] || die "run it without sudo, it asks for root when needed"
[ "$(findmnt -no FSTYPE /)" != tmpfs ] || die "this host is already impermanent"
if pgrep -u "$(id -u)" -lx '\.?claude(-wrap.*)?' 2>/dev/null; then
  die "close Claude Code first, it keeps writing to ~/.claude.json"
fi

# The hash in use, not a new one: same password, so the keyring still unlocks at login.
# shellcheck disable=SC2016 # expanded by the inner shell
sudo bash -euo pipefail -c '
  umask 077
  hash=$(getent shadow "$1" | cut -d: -f2)
  [[ $hash == \$* ]] || { echo "error: $1 has no usable password" >&2; exit 1; }
  mkdir -p /passwords
  chmod 0700 /passwords
  printf "%s\n" "$hash" > "/passwords/$1.new"
  mv "/passwords/$1.new" "/passwords/$1"
' _ "$USER"
echo "saved   the password hash in /passwords/$USER"

copy() {
  if [ ! -e "$1" ]; then
    echo "skipped $1, it doesn't exist"
  elif cmp -s "$1" "$2"; then
    echo "same    $2"
  else
    mkdir -p "$(dirname "$2")"
    # Numbered backups: after a rollback the copy can be newer than the original.
    cp -p --backup=numbered "$1" "$2"
    echo "copied  $1 -> $2"
  fi
}
copy "$HOME/.zsh_history" "$HOME/.local/state/zsh/history"
copy "$HOME/.claude.json" "$HOME/.claude/.claude.json"

# Without them the next generation could not be signed for Secure Boot.
sudo test -d /var/lib/sbctl/keys || echo "warning: no Secure Boot keys in /var/lib/sbctl/keys"

echo
echo "Ready. Enable nixos.impermanence for this host, then:"
echo "  sudo nixos-rebuild boot --flake .#$(uname -n)"
echo "  reboot"
