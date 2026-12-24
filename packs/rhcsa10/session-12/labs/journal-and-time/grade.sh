#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading journal-and-time"

task persistent
check_sudo_on '/var/log/journal exists' servera "$V"'test -d /var/log/journal'
task limit
check_sudo_on 'journald limit SystemMaxUse=200M is set' servera "$V"'grep -q "SystemMaxUse=200M" /etc/systemd/journald.conf.d/lab.conf'
task zone
check_sudo_on 'Time zone is Asia/Riyadh' servera "$V"'[ "$(timedatectl show -p Timezone --value)" = Asia/Riyadh ]'
task server
check_sudo_on 'chrony.conf has the lab server' servera "$V"'grep -Eq "^server 172.25.250.9( .*)?iburst" /etc/chrony.conf'
task ntp
check_sudo_on 'chronyd is active' servera "$V"'systemctl is-active chronyd'
check_sudo_on 'chronyd is enabled' servera "$V"'systemctl is-enabled chronyd'
check_sudo_on 'NTP is turned on' servera "$V"'[ "$(timedatectl show -p NTP --value)" = yes ]'

summary
