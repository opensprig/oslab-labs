#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install cronie at >/dev/null
systemctl enable --now crond atd >/dev/null 2>&1
crontab -u student -r 2>/dev/null || true
rm -f /etc/cron.d/labreport /usr/local/bin/labreport.sh /home/student/oldjob.done
for j in $(atq -q a 2>/dev/null | awk '{print $1}'); do atrm $j; done
printf '#!/bin/bash\ndate >> /var/log/labreport.log\n' > /usr/local/bin/labreport.sh
chmod +x /usr/local/bin/labreport.sh
echo 'touch /home/student/oldjob.done' | su - student -c 'at now + 3 days' 2>/dev/null
EOS
)"
info "Lab cron-at is ready. Log in with: ssh ${LAB_USER}@servera"
