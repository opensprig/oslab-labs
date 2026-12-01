#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
umount /exam/lv 2>/dev/null || true
[ -f /var/lib/lab-fstab.orig ] && cp /var/lib/lab-fstab.orig /etc/fstab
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
timedatectl set-timezone UTC
systemctl daemon-reload
EOS
)"
info "Lab mock-exam cleaned up."
