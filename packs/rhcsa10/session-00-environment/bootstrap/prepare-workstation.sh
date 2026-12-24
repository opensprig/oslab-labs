#!/usr/bin/env bash
# Run on workstation as the student user (not root), from the cloned repository:
#   ./packs/rhcsa10/session-00-environment/bootstrap/prepare-workstation.sh   (install.sh runs it with --local)
# It installs the oslab command, sets up SSH keys to servera and serverb, and
# makes the first SSH login prompt-free (the lab machines' SSH fingerprints are accepted, see lib/hostkeys.sh). You type the lab user's password twice.
# In the one-VM lab (LAB_MODE=single) run it on servera: the key is copied to servera itself, so
# `ssh servera` (or serverb, workstation) in a lab step works without a password. You type it once.
#   --local   do only the steps on this VM (the oslab command, the SSH key and config); `oslab doctor` copies the
#             key to servera and serverb later, once they are up. install.sh uses this.
set -euo pipefail

local_only=no
[ "${1:-}" = "--local" ] && local_only=yes

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this as the student user, not as root." >&2
  exit 1
fi

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)"
export OSLAB_ROOT="$repo"
# shellcheck disable=SC1091
. "$repo/lib/env.sh"

echo "1/3 Installing the oslab command"
if [ -w "${OSLAB_BIN_DIR:-/usr/local/bin}" ]; then ln -sf "$repo/bin/oslab" "${OSLAB_BIN_DIR:-/usr/local/bin}/oslab"
else sudo ln -sf "$repo/bin/oslab" "${OSLAB_BIN_DIR:-/usr/local/bin}/oslab"; fi

echo "2/3 Creating an SSH key if you do not have one, and trusting the lab machines' SSH fingerprints"
mkdir -p ~/.ssh
chmod 700 ~/.ssh
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -q -t ed25519 -N '' -f ~/.ssh/id_ed25519

# Never stop at the SSH fingerprint question for the lab machines (by short name, full name or address).
# shellcheck disable=SC1091
. "$repo/lib/hostkeys.sh"
add_lab_ssh_config
learn_lab_host_keys

if [ "$local_only" = yes ] && [ "${LAB_MODE:-three}" = single ]; then
  echo "3/3 Skipped: oslab doctor sets up 'ssh servera' on this VM"
elif [ "$local_only" = yes ]; then
  echo "3/3 Skipped: oslab doctor copies your key to servera and serverb once they are up"
elif [ "${LAB_MODE:-three}" = single ]; then
  # One-VM lab: workstation, servera and serverb are all this VM.
  echo "3/3 Copying your key to this VM, so 'ssh servera' works in lab steps (password: the lab user password)"
  ssh-copy-id -o StrictHostKeyChecking=accept-new "${LAB_USER}@servera"
else
  echo "3/3 Copying your key to servera and serverb (password: the lab user password)"
  for h in servera serverb; do
    ssh-copy-id -o StrictHostKeyChecking=accept-new "${LAB_USER}@${h}"
  done
fi

echo
if [ "$local_only" = yes ]; then echo "Done. Next: run oslab doctor"
else echo "Done. Next: run ./session-00-environment/bootstrap/verify-env.sh"; fi
