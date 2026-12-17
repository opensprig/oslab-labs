#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
for u in liam noor guest; do id $u >/dev/null 2>&1 && userdel -r $u 2>/dev/null || true; done
getent group dev >/dev/null && groupdel dev || true
rm -rf /srv/devshare /home/student/suid.txt
EOS
)"
info "Lab shared-directory cleaned up."
