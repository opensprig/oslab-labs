#!/usr/bin/env bash
# RHCE lab pack: prepare control, as the student user (install.sh --pack rhce10 runs this).
# It links the oslab command, creates your SSH key, trusts the lab machines' SSH fingerprints, installs ansible-core,
# and copies your key to node1 and node2 (you type the lab user's password once per node). In the one-VM lab the key
# is copied to control itself, so `ssh node1` and Ansible work there too.
set -euo pipefail
if [ "$(id -u)" -eq 0 ]; then echo "Run this as the student user, not as root." >&2; exit 1; fi
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
export OSLAB_ROOT="$repo" OSLAB_PACK=rhce10
# shellcheck disable=SC1091
. "$repo/lib/env.sh"

echo "1/4 Installing the oslab command"
if [ -w "${OSLAB_BIN_DIR:-/usr/local/bin}" ]; then ln -sf "$repo/bin/oslab" "${OSLAB_BIN_DIR:-/usr/local/bin}/oslab"
else sudo ln -sf "$repo/bin/oslab" "${OSLAB_BIN_DIR:-/usr/local/bin}/oslab"; fi

echo "2/4 Creating an SSH key if you do not have one, and trusting the lab machines' SSH fingerprints"
mkdir -p ~/.ssh && chmod 700 ~/.ssh
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -q -t ed25519 -N '' -f ~/.ssh/id_ed25519
# shellcheck disable=SC1091
. "$repo/lib/hostkeys.sh"
add_lab_ssh_config
learn_lab_host_keys

echo "3/4 Installing Ansible (ansible-core) on control"
if command -v ansible >/dev/null 2>&1; then echo "  ansible is already installed: $(ansible --version | head -n1)"
else sudo dnf install -y ansible-core; fi

if [ "${OSLAB_SKIP_COPY_ID:-no}" = yes ]; then
  echo "4/4 Skipped: copy your key later with ssh-copy-id"
elif [ "${LAB_MODE:-three}" = single ]; then
  echo "4/4 Copying your key to this VM, so 'ssh node1' and Ansible work here (password: the lab user password)"
  ssh-copy-id -o StrictHostKeyChecking=accept-new "${LAB_USER}@control"
else
  echo "4/4 Copying your key to node1 and node2 (password: the lab user password, once per node)"
  for h in node1 node2; do ssh-copy-id -o StrictHostKeyChecking=accept-new "${LAB_USER}@${h}"; done
fi
echo
echo "Done. Next: oslab doctor"
