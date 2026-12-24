#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
dnf -y install cronie at >/dev/null
systemctl enable --now crond atd
crontab -r -u student 2>/dev/null || true
rm -f /etc/cron.d/labbackup /etc/systemd/system/labtimer.timer /etc/systemd/system/labtimer.service /etc/tmpfiles.d/lab.conf
rm -rf /run/lab-tmp
for j in $(atq | cut -f1); do atrm $j; done
printf "#!/bin/bash\necho backup >> /tmp/labbackup.log\n" > /usr/local/bin/labbackup.sh
chmod 755 /usr/local/bin/labbackup.sh
printf "[Unit]\nDescription=Lab timer job\n[Service]\nType=oneshot\nExecStart=/usr/local/bin/labbackup.sh\n" > /etc/systemd/system/labtimer.service
systemctl daemon-reload
EOS
)"
info "Lab scheduling-tasks is ready. Log in with: ssh ${LAB_USER}@servera"
