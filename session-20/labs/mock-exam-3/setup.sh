#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
lsblk "$D1" >/dev/null 2>&1 || { echo "Disk $D1 not found. Add a 1 GB disk to servera or set LAB_DISK1." >&2; exit 1; }
umount /exam3/data 2>/dev/null || true
sed -i '/exam3/d' /etc/fstab
lvremove -f vgexam3 2>/dev/null || true; vgremove -f vgexam3 2>/dev/null || true; pvremove -f "$D1" 2>/dev/null || true
wipefs -a -f "$D1" >/dev/null
id auditor >/dev/null 2>&1 && userdel -r auditor || true
dnf -y install httpd policycoreutils-python-utils firewalld >/dev/null
systemctl enable --now firewalld >/dev/null 2>&1
systemctl disable --now httpd exam3 2>/dev/null || true
rm -rf /etc/httpd/conf.d/exam3.conf /etc/systemd/system/exam3.service /exam3 /etc/profile.d/exam3.sh /etc/systemd/journald.conf.d/exam3.conf
semanage fcontext -d '/exam3/site(/.*)?' 2>/dev/null || true
semanage port -d -t http_port_t -p tcp 8083 2>/dev/null || true
firewall-cmd --permanent --remove-port=8083/tcp >/dev/null 2>&1 || true
firewall-cmd --reload >/dev/null
setsebool -P httpd_can_network_connect_db off 2>/dev/null || true
sed -i '/exam3.example.com/d' /etc/hosts
pkill -f '[s]leep 7777' 2>/dev/null || true
mkdir -p /exam3/site
echo "exam3 site" > /exam3/site/index.html
echo "note" > /home/student/exam3-note.txt; chown student:student /home/student/exam3-note.txt
systemctl daemon-reload
EOS
)"
info "Lab mock-exam-3 is ready. Log in with: ssh ${LAB_USER}@servera"
