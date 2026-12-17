#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
umount /exam3/data 2>/dev/null || true
sed -i '/exam3/d' /etc/fstab
lvremove -f vgexam3 2>/dev/null || true; vgremove -f vgexam3 2>/dev/null || true; pvremove -f "$D1" 2>/dev/null || true
wipefs -a -f "$D1" >/dev/null
id auditor >/dev/null 2>&1 && userdel -r auditor || true
systemctl disable --now httpd exam3 2>/dev/null || true
rm -rf /etc/httpd/conf.d/exam3.conf /etc/systemd/system/exam3.service /exam3 /etc/profile.d/exam3.sh /etc/systemd/journald.conf.d/exam3.conf /home/student/exam3-note.txt
semanage fcontext -d '/exam3/site(/.*)?' 2>/dev/null || true
semanage port -d -t http_port_t -p tcp 8083 2>/dev/null || true
firewall-cmd --permanent --remove-port=8083/tcp >/dev/null 2>&1 || true
firewall-cmd --reload >/dev/null 2>&1 || true
setsebool -P httpd_can_network_connect_db off 2>/dev/null || true
sed -i '/exam3.example.com/d' /etc/hosts
pkill -f '[s]leep 7777' 2>/dev/null || true
systemctl daemon-reload
EOS
)"
info "Lab mock-exam-3 cleaned up."
