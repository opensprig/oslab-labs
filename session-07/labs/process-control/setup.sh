#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
pkill -f "[l]abhog.sh" || true
pkill -f "[s]leep 7777" || true
pkill -f "[s]leep 6666" || true
rm -f /home/student/hog.pid
printf "#!/bin/bash\nwhile :; do :; done\n" > /usr/local/bin/labhog.sh
chmod 755 /usr/local/bin/labhog.sh
su - student -c "nohup /usr/local/bin/labhog.sh >/dev/null 2>&1 &"
su - student -c "nohup sleep 7777 >/dev/null 2>&1 &"
sleep 1
EOS
)"
info "Lab process-control is ready. Log in with: ssh ${LAB_USER}@servera"
