#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install dnf-plugins-core >/dev/null
dnf -y remove zip unzip tree >/dev/null 2>&1 || true
rm -rf /home/student/rpms /home/student/semanage-pkg.txt /home/student/zip-txn.txt /home/student/repos.txt
mkdir -p /home/student/rpms
dnf download --destdir=/home/student/rpms tree >/dev/null
chown -R student:student /home/student/rpms
EOS
)"
info "Lab dnf-history is ready. Log in with: ssh ${LAB_USER}@servera"
