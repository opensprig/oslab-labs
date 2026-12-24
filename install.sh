#!/usr/bin/env bash
# Install or update the OpenSprig labs (oslab and its lab packs) on workstation, as the student user (not root):
#   curl -fsSL https://raw.githubusercontent.com/opensprig/oslab-labs/main/install.sh | bash
# Choose the course's lab pack with --pack (default rhcsa10, the RHCSA labs):
#   curl -fsSL https://raw.githubusercontent.com/opensprig/oslab-labs/main/install.sh | bash -s -- --pack rhcsa10
# One-VM lab (one Linux VM for everything): add --single. The VM's network is not changed.
#   curl -fsSL https://raw.githubusercontent.com/opensprig/oslab-labs/main/install.sh | bash -s -- --single
# It downloads the labs to ~/oslab-labs (or updates them), links the oslab command, creates your SSH key and
# SSH settings, and offers to run `oslab doctor`. It never asks for a password except sudo, once, to link oslab.
# Then: `oslab login EMAIL` once, and `oslab connect` (runs in the background from then on).
# Settings (all optional): OSLAB_REPO (where to download from), OSLAB_DIR (where to put the labs).
set -euo pipefail

single=no
pack=rhcsa10
while [ $# -gt 0 ]; do
  case "$1" in
    --single) single=yes ;;
    --pack) shift; pack="${1:-}" ;;
    --pack=*) pack="${1#--pack=}" ;;
    -h|--help) echo "Usage: install.sh [--pack NAME] [--single]   (NAME: the course's lab pack, default rhcsa10; --single: the one-VM lab)"; exit 0 ;;
    *) echo "Unknown option: $1 (use --pack NAME, or --single for the one-VM lab)" >&2; exit 1 ;;
  esac
  shift
done
if ! [[ "$pack" =~ ^[a-z][a-z0-9-]{1,30}$ ]]; then echo "Not a lab pack name: '$pack'." >&2; exit 1; fi

repo_url="${OSLAB_REPO:-https://github.com/opensprig/oslab-labs}"
dir="${OSLAB_DIR:-$HOME/oslab-labs}"

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this as the student user, not as root." >&2
  exit 1
fi
command -v git >/dev/null 2>&1 || { echo "git is not installed. Run: sudo dnf install -y git   then run this again." >&2; exit 1; }

if [ -d "$dir/.git" ]; then
  echo "Updating the labs in $dir"
  if ! git -C "$dir" pull --ff-only; then
    # The labs' history on GitHub was rewritten on 2026-12-21, so older copies cannot fast-forward. A copy with no
    # changes of its own is moved to the new history; one with changes is kept aside and a fresh copy is downloaded.
    if git -C "$dir" fetch origin && ! git -C "$dir" merge-base --is-ancestor HEAD origin/main 2>/dev/null; then
      if [ -z "$(git -C "$dir" status --porcelain)" ]; then
        git -C "$dir" reset --hard origin/main
        echo "Your copy of the labs was moved to the new version."
      else
        old="$dir.before-$(date +%Y%m%d-%H%M%S)"
        mv "$dir" "$old"
        git clone "$repo_url" "$dir"
        echo "Your copy had changes of its own; it is kept in $old and a fresh copy is in $dir."
      fi
    else
      echo "Could not update (you may have changed files there). The labs you already have are still installed." >&2
    fi
  fi
elif [ -e "$dir" ]; then
  echo "$dir exists but is not a copy of the labs. Move it away or set OSLAB_DIR to another folder." >&2
  exit 1
else
  echo "Downloading the labs to $dir"
  git clone "$repo_url" "$dir"
fi

# The course's lab pack: it must be in this copy; oslab doctor and Check my lab use it.
if [ ! -f "$dir/packs/$pack/pack.json" ]; then
  echo "There is no lab pack '$pack' in the labs. Packs: $(cd "$dir/packs" && ls -d -- */ 2>/dev/null | tr -d / | tr '\n' ' ')" >&2
  exit 1
fi
mkdir -p "${OSLAB_CONFIG_DIR:-$HOME/.config/oslab}"
printf '%s\n' "$pack" > "${OSLAB_CONFIG_DIR:-$HOME/.config/oslab}/pack"

# One-VM lab: remember it in /etc/oslab.env (the same line `oslab doctor` and configure-network.sh look for).
if [ "$single" = yes ]; then
  sys_env="${OSLAB_SYSTEM_ENV:-/etc/oslab.env}"
  mark="# lab size, set by configure-network.sh"
  if ! grep -q '^[^#]*LAB_MODE:=single' "$sys_env" 2>/dev/null; then
    echo "One-VM lab: saving LAB_MODE=single in $sys_env (sudo may ask for your password)"
    as_root=(sudo); [ -w "$(dirname "$sys_env")" ] && as_root=()
    "${as_root[@]}" touch "$sys_env"
    "${as_root[@]}" sed -i "/${mark}\$/d" "$sys_env"
    printf ': "${LAB_MODE:=single}"  %s\n' "$mark" | "${as_root[@]}" tee -a "$sys_env" >/dev/null
  fi
  export LAB_MODE=single
fi

export OSLAB_PACK="$pack"
if [ -x "$dir/packs/$pack/session-00-environment/prepare.sh" ]; then
  "$dir/packs/$pack/session-00-environment/prepare.sh"
else
  # A pack without its own preparation: just the oslab command.
  if [ -w "${OSLAB_BIN_DIR:-/usr/local/bin}" ]; then ln -sf "$dir/bin/oslab" "${OSLAB_BIN_DIR:-/usr/local/bin}/oslab"
  else sudo ln -sf "$dir/bin/oslab" "${OSLAB_BIN_DIR:-/usr/local/bin}/oslab"; fi
fi

echo
echo "oslab is ready: $(oslab version 2>/dev/null || echo installed)"
if [ -r /dev/tty ] && [ -t 1 ]; then
  read -r -p "Check and fix your lab VMs now (oslab doctor)? [Y/n] " ans </dev/tty || ans=n
  case "$ans" in ""|y|Y|yes|Yes|YES) oslab doctor </dev/tty ;; esac
else
  echo "Next: run  oslab doctor"
fi
echo "Then, once: oslab login EMAIL (the email you sign in with), and oslab connect. After that the buttons on your"
echo "lab pages (Start, Check, Finish, Check my lab) run here, and oslab connect keeps running in the background."
