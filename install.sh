#!/usr/bin/env bash
# Install or update the OpenSprig RHCSA labs on workstation, as the student user (not root):
#   curl -fsSL https://raw.githubusercontent.com/opensprig/rhcsa10-labs/main/install.sh | bash
# It downloads the labs to ~/rhcsa10-labs (or updates them), links the oslab command, creates your SSH key and
# SSH settings, and offers to run `oslab doctor`. It never asks for a password except sudo, once, to link oslab.
# Settings (all optional): OSLAB_REPO (where to download from), OSLAB_DIR (where to put the labs).
set -euo pipefail

repo_url="${OSLAB_REPO:-https://github.com/opensprig/rhcsa10-labs}"
dir="${OSLAB_DIR:-$HOME/rhcsa10-labs}"

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this as the student user, not as root." >&2
  exit 1
fi
command -v git >/dev/null 2>&1 || { echo "git is not installed. Run: sudo dnf install -y git   then run this again." >&2; exit 1; }

if [ -d "$dir/.git" ]; then
  echo "Updating the labs in $dir"
  if ! git -C "$dir" pull --ff-only; then
    echo "Could not update (you may have changed files there). The labs you already have are still installed." >&2
  fi
elif [ -e "$dir" ]; then
  echo "$dir exists but is not a copy of the labs. Move it away or set OSLAB_DIR to another folder." >&2
  exit 1
else
  echo "Downloading the labs to $dir"
  git clone "$repo_url" "$dir"
fi

"$dir/session-00-environment/bootstrap/prepare-workstation.sh" --local

echo
echo "oslab is ready: $(oslab version 2>/dev/null || echo installed)"
if [ -r /dev/tty ] && [ -t 1 ]; then
  read -r -p "Check and fix your lab VMs now (oslab doctor)? [Y/n] " ans </dev/tty || ans=n
  case "$ans" in ""|y|Y|yes|Yes|YES) oslab doctor </dev/tty ;; esac
else
  echo "Next: run  oslab doctor"
fi
