#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
on_sudo servera "$V$(cat <<'EOS'
rm -f /home/student/sshd.txt /home/student/priority.txt /home/student/tagged.txt /home/student/recent.txt /home/student/mine.txt
logger -t labfilter -p user.info "labfilter info one"
logger -t labfilter -p user.notice "labfilter notice two"
logger -t labfilter -p user.warning "labfilter warning three"
logger -t labfilter -p user.err "labfilter error four"
logger -t labfilter -p user.crit "labfilter critical five"
EOS
)"
info "Lab journal-filters is ready. Log in with: ssh ${LAB_USER}@servera"
