#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install httpd policycoreutils-python-utils audit curl >/dev/null
setenforce 1
systemctl enable --now auditd >/dev/null 2>&1 || true
semanage fcontext -d '/srv/blog(/.*)?' 2>/dev/null || true
rm -rf /srv/blog /home/student/avc.txt /home/student/denied-type.txt
mkdir /srv/blog
echo "blog page" > /srv/blog/index.html
chmod -R a+rX /srv/blog
ls -Zd /srv/blog | awk '{print $1}' | cut -d: -f3 > /var/lib/lab-denied-type
printf 'Alias /blog /srv/blog\n<Directory /srv/blog>\n    Require all granted\n</Directory>\n' > /etc/httpd/conf.d/labblog.conf
systemctl enable --now httpd >/dev/null 2>&1
systemctl restart httpd
curl -s -o /dev/null http://localhost/blog/ || true
sleep 1
EOS
)"
info "Lab selinux-denials is ready. Log in with: ssh ${LAB_USER}@servera"
