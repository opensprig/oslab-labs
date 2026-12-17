#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading timers-tmpfiles"

task service
check_sudo_on 'labtick.service is a oneshot service for labtick.sh' servera "$V"'grep -q '\''^Type=oneshot'\'' /etc/systemd/system/labtick.service && grep -q '\''^ExecStart=/usr/local/bin/labtick.sh'\'' /etc/systemd/system/labtick.service'
task timer
check_sudo_on 'labtick.timer has a [Timer] section with a 2 minute interval' servera "$V"'grep -q '\''^\[Timer\]'\'' /etc/systemd/system/labtick.timer && grep -Eq '\''^OnUnitActiveSec=2min|^OnCalendar=.*/2'\'' /etc/systemd/system/labtick.timer'
check_sudo_on 'labtick.timer is installed in timers.target' servera "$V"'grep -q '\''^WantedBy=timers.target'\'' /etc/systemd/system/labtick.timer'
task enable
check_sudo_on 'labtick.timer is active' servera "$V"'systemctl is-active labtick.timer'
check_sudo_on 'labtick.timer is enabled' servera "$V"'systemctl is-enabled labtick.timer | grep -qx enabled'
task list
check_sudo_on 'timers.txt lists labtick.timer' servera "$V"'grep -q '\''labtick'\'' /home/student/timers.txt'
task tmpfiles
check_sudo_on 'the rule is in labtmp.conf' servera "$V"'grep -Eq '\''^d[[:space:]]+/run/labtmp[[:space:]]+0?750[[:space:]]+student[[:space:]]+student[[:space:]]+1d'\'' /etc/tmpfiles.d/labtmp.conf'
check_sudo_on '/run/labtmp exists with mode 750 and owner student' servera "$V"'[ "$(stat -c "%a %U" /run/labtmp)" = "750 student" ]'

summary
