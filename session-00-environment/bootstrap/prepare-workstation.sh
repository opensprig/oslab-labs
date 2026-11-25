#!/usr/bin/env bash
# Run on workstation as the student user (not root), from the cloned repository:
#   ./session-00-environment/bootstrap/prepare-workstation.sh
# It installs the oslab command, sets up SSH keys to servera and serverb, and
# makes the first SSH login prompt-free. You type the student password (student) twice.
set -euo pipefail

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this as the student user, not as root." >&2
  exit 1
fi

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

echo "1/3 Installing the oslab command"
sudo ln -sf "$repo/bin/oslab" /usr/local/bin/oslab

echo "2/3 Creating an SSH key if you do not have one"
mkdir -p ~/.ssh
chmod 700 ~/.ssh
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -q -t ed25519 -N '' -f ~/.ssh/id_ed25519

if ! grep -q '^Host servera serverb' ~/.ssh/config 2>/dev/null; then
  cat >> ~/.ssh/config <<'CFG'
Host servera serverb workstation
    User student
    StrictHostKeyChecking accept-new
CFG
  chmod 600 ~/.ssh/config
fi

echo "3/3 Copying your key to servera and serverb (password: student)"
for h in servera serverb; do
  ssh-copy-id -o StrictHostKeyChecking=accept-new "student@${h}"
done

echo
echo "Done. Next: run ./session-00-environment/bootstrap/verify-env.sh"
