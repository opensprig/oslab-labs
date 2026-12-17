#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading journal-maintenance"

task usage
check_sudo_on 'disk-usage.txt shows the space used' servera "$V"'grep -Eq '\''[0-9.]+[KMG]'\'' /home/student/disk-usage.txt'
task boots
check_sudo_on 'boots.txt lists at least one boot' servera "$V"'[ "$(wc -l < /home/student/boots.txt)" -ge 1 ] && grep -Eq '\''[0-9a-f]{32}'\'' /home/student/boots.txt'
task vacuum
check_sudo_on 'vacuum.txt shows the vacuum result' servera "$V"'grep -qi '\''vacuum'\'' /home/student/vacuum.txt'
task group
check_sudo_on 'student is in the group systemd-journal' servera "$V"'id -nG student | tr '\'' '\'' '\''\n'\'' | grep -qx systemd-journal'

summary
