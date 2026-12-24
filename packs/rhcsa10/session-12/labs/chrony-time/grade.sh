#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading chrony-time"

task timedate
check_sudo_on 'timedate.txt has the time zone line' servera "$V"'grep -q '\''Time zone'\'' /home/student/timedate.txt'
task tracking
check_sudo_on 'tracking.txt has the reference line' servera "$V"'grep -q '\''Reference ID'\'' /home/student/tracking.txt'
task sources
check_sudo_on 'sources.txt has the sources table' servera "$V"'grep -q '\''MS Name/IP address'\'' /home/student/sources.txt'
task makestep
check_sudo_on 'chrony.conf has makestep 1.0 3' servera "$V"'grep -Eq '\''^makestep[[:space:]]+1(\.0)?[[:space:]]+3'\'' /etc/chrony.conf'
task allow
check_sudo_on 'chrony.conf allows 172.25.250.0/24' servera "$V"'grep -Eq '\''^allow[[:space:]]+172.25.250.0/24'\'' /etc/chrony.conf'
check_sudo_on 'chronyd is active' servera "$V"'systemctl is-active chronyd'

summary
