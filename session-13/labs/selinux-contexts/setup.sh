#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install policycoreutils-python-utils >/dev/null
setenforce 1
sed -i "s/^SELINUX=.*/SELINUX=enforcing/" /etc/selinux/config
semanage fcontext -d "/web(/.*)?" 2>/dev/null || true
rm -rf /web /home/student/context.txt
mkdir /web
echo "SELinux lab" > /web/index.html
restorecon -Rv /web >/dev/null
EOS
)"
info "Lab selinux-contexts is ready. Log in with: ssh ${LAB_USER}@servera"
