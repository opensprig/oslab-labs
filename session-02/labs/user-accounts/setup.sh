#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera
on_sudo servera "LABPW=$(printf '%q' "$LAB_TEST_PASSWORD");"'
  for u in maria svc-backup; do id "$u" >/dev/null 2>&1 && userdel -r "$u" 2>/dev/null || true; done
  id tom >/dev/null 2>&1 && userdel -r tom 2>/dev/null || true
  id temp1 >/dev/null 2>&1 && userdel -r temp1 2>/dev/null || true
  useradd -m -c "Temporary" -s /bin/bash tom
  echo "tom:$LABPW" | chpasswd
  useradd -m temp1
'
info "Lab user-accounts is ready. Log in with: ssh ${LAB_USER}@servera"
