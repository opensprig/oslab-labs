#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install httpd policycoreutils-python-utils setroubleshoot-server curl >/dev/null
setenforce 1
systemctl disable --now httpd 2>/dev/null || true
semanage port -d -t http_port_t -p tcp 8888 2>/dev/null || true
semanage fcontext -d "/srv/labsite(/.*)?" 2>/dev/null || true
setsebool -P httpd_enable_homedirs off
rm -rf /srv/labsite
mkdir /srv/labsite
echo "labsite ok" > /srv/labsite/index.html
printf "Listen 8888\n<VirtualHost *:8888>\nDocumentRoot /srv/labsite\n<Directory /srv/labsite>\nRequire all granted\n</Directory>\n</VirtualHost>\n" > /etc/httpd/conf.d/labsite.conf
EOS
)"
info "Lab selinux-troubleshooting is ready. Log in with: ssh ${LAB_USER}@servera"
