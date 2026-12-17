#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
crontab -u student -r 2>/dev/null || true
rm -f /etc/cron.d/labreport /usr/local/bin/labreport.sh /home/student/oldjob.done /home/student/at-ran
for j in $(atq 2>/dev/null | awk '{print $1}'); do atrm $j; done
EOS
)"
info "Lab cron-at cleaned up."
