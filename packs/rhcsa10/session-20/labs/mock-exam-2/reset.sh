#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
umount /exam2/part 2>/dev/null || true
swapoff /swapfile-exam 2>/dev/null || true
sed -i '/exam2/d; /swapfile-exam/d' /etc/fstab
rm -rf /swapfile-exam /exam2
wipefs -a -f "$D1" >/dev/null; partprobe "$D1" 2>/dev/null || true
for u in dev1 dev2; do crontab -u $u -r 2>/dev/null || true; id $u >/dev/null 2>&1 && userdel -r $u 2>/dev/null || true; done
getent group devs >/dev/null && groupdel devs || true
rm -f /etc/sudoers.d/devs
dnf -y remove tmux lsof >/dev/null 2>&1 || true
timedatectl set-timezone UTC
sed -i '/172.25.250.9/d' /etc/chrony.conf 2>/dev/null || true
setsebool -P httpd_can_sendmail off 2>/dev/null || true
firewall-cmd --permanent --remove-port=8081/tcp >/dev/null 2>&1 || true
firewall-cmd --permanent --remove-service=ntp >/dev/null 2>&1 || true
firewall-cmd --reload >/dev/null 2>&1 || true
sed -i '/files.example.com/d' /etc/hosts
pkill -f '[s]leep 9999' 2>/dev/null || true
systemctl daemon-reload
EOS
)"
info "Lab mock-exam-2 cleaned up."
