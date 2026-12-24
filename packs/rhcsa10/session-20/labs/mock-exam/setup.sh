#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
lsblk "$D1" >/dev/null 2>&1 || { echo "Disk $D1 not found. Add a 1 GB disk to servera or set LAB_DISK1." >&2; exit 1; }
dnf -y install httpd firewalld cronie policycoreutils-python-utils >/dev/null
systemctl enable --now firewalld crond
[ -f /var/lib/lab-fstab.orig ] && cp /var/lib/lab-fstab.orig /etc/fstab || cp /etc/fstab /var/lib/lab-fstab.orig
umount /exam/lv 2>/dev/null || true
lvremove -f vgexam 2>/dev/null || true
vgremove -f vgexam 2>/dev/null || true
pvremove -f "$D1" 2>/dev/null || true
wipefs -a -f "$D1" >/dev/null
systemctl disable --now httpd 2>/dev/null || true
id examuser >/dev/null 2>&1 && userdel -r examuser || true
getent group examteam >/dev/null && groupdel examteam || true
semanage fcontext -d "/exam/web(/.*)?" 2>/dev/null || true
firewall-cmd --permanent --remove-service=http >/dev/null 2>&1 || true
firewall-cmd --reload >/dev/null
rm -rf /exam
sed -i "/intranet.example.com/d" /etc/hosts
dnf -y remove tree rsync >/dev/null 2>&1 || true
timedatectl set-timezone UTC
mkdir -p /exam/web
echo "exam site" > /exam/web/index.html
systemctl daemon-reload
EOS
)"
info "Lab mock-exam is ready. Log in with: ssh ${LAB_USER}@servera"
