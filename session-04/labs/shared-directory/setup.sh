#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
for u in liam noor guest; do id $u >/dev/null 2>&1 && userdel -r $u 2>/dev/null || true; done
getent group dev >/dev/null && groupdel dev || true
rm -rf /srv/devshare /home/student/suid.txt
groupadd dev
useradd -m -G dev liam; useradd -m -G dev noor; useradd -m guest
for u in liam noor guest; do echo "$u:$PW" | chpasswd; done
command -v setfacl >/dev/null || dnf -y install acl >/dev/null
EOS
)"
info "Lab shared-directory is ready. Log in with: ssh ${LAB_USER}@servera"
