#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera
on_sudo servera '
  rm -f /etc/sudoers.d/opsuser
  for u in devuser opsuser; do
    id "$u" >/dev/null 2>&1 && userdel -r "$u" 2>/dev/null || true
  done
'
info "Lab superuser-access cleaned up."
