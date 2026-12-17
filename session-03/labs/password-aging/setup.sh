#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
for u in ravi lena newhire; do id $u >/dev/null 2>&1 && userdel -r $u 2>/dev/null || true; done
[ -f /var/lib/lab-login.defs.orig ] && cp /var/lib/lab-login.defs.orig /etc/login.defs || cp /etc/login.defs /var/lib/lab-login.defs.orig
rm -f /home/student/ravi-aging.txt
for u in ravi lena; do useradd -m $u; echo "$u:$PW" | chpasswd; done
EOS
)"
info "Lab password-aging is ready. Log in with: ssh ${LAB_USER}@servera"
