#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install createrepo_c >/dev/null
rm -rf /var/lab-repo /etc/yum.repos.d/lab-local.repo /home/student/owner.txt
dnf -y remove tree lsof >/dev/null 2>&1 || true
mkdir -p /var/lab-repo
dnf download --destdir /var/lab-repo tree >/dev/null
createrepo_c /var/lab-repo >/dev/null
EOS
)"
info "Lab rpm-dnf is ready. Log in with: ssh ${LAB_USER}@servera"
