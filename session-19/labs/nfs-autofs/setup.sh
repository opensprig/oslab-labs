#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera serverb
on_sudo serverb "$V$(cat <<'EOS'
dnf -y install nfs-utils firewalld >/dev/null
systemctl enable --now firewalld
mkdir -p /export/data /etc/exports.d
echo "lab-nfs share" > /export/data/readme.txt
echo "/export/data ${SUBNET}.0/24(rw,sync)" > /etc/exports.d/lab.exports
systemctl enable --now nfs-server
exportfs -rav >/dev/null
firewall-cmd --permanent --add-service=nfs >/dev/null
firewall-cmd --reload >/dev/null
EOS
)"
on_sudo servera "$V$(cat <<'EOS'
dnf -y install nfs-utils autofs >/dev/null
umount /mnt/nfs-test 2>/dev/null || true
systemctl disable --now autofs 2>/dev/null || true
umount /shares/data 2>/dev/null || true
rm -rf /etc/auto.master.d/lab.autofs /etc/auto.lab /mnt/nfs-test /home/student/exports.txt
EOS
)"
info "Lab nfs-autofs is ready. Log in with: ssh ${LAB_USER}@servera"
