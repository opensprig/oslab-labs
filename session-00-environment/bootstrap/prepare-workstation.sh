#!/usr/bin/env bash
# Run on workstation as the student user (not root), from the cloned repository:
#   ./session-00-environment/bootstrap/prepare-workstation.sh
# It installs the oslab command, sets up SSH keys to servera and serverb, and
# makes the first SSH login prompt-free. You type the lab user's password twice.
# In the one-VM lab (LAB_MODE=single) run it on servera: the key is copied to servera itself, so
# `ssh servera` (or serverb, workstation) in a lab step works without a password. You type it once.
set -euo pipefail

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this as the student user, not as root." >&2
  exit 1
fi

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export OSLAB_ROOT="$repo"
# shellcheck disable=SC1091
. "$repo/lib/env.sh"

echo "1/3 Installing the oslab command"
sudo ln -sf "$repo/bin/oslab" /usr/local/bin/oslab

echo "2/3 Creating an SSH key if you do not have one"
mkdir -p ~/.ssh
chmod 700 ~/.ssh
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -q -t ed25519 -N '' -f ~/.ssh/id_ed25519

if ! grep -q '^Host servera serverb' ~/.ssh/config 2>/dev/null; then
  cat >> ~/.ssh/config <<CFG
Host servera serverb workstation
    User ${LAB_USER}
    StrictHostKeyChecking accept-new
CFG
  chmod 600 ~/.ssh/config
fi

if [ "${LAB_MODE:-three}" = single ]; then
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
echo "Done. Next: run ./session-00-environment/bootstrap/verify-env.sh"
