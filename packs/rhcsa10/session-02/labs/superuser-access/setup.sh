#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera
on_sudo servera "LABPW=$(printf '%q' "$LAB_TEST_PASSWORD");"'
  rm -f /etc/sudoers.d/opsuser
  for u in devuser opsuser; do
    id "$u" >/dev/null 2>&1 || useradd "$u"
    echo "$u:$LABPW" | chpasswd
    gpasswd -d "$u" wheel >/dev/null 2>&1 || true
  done
'
info "Lab superuser-access is ready. Log in with: ssh ${LAB_USER}@servera"
