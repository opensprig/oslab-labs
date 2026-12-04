#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading scheduling-tasks"

task usercron
check_sudo_on 'student has the labcron job every 5 minutes' servera "$V"'crontab -l -u student | grep -Eq "^\*/5 \* \* \* \* .*labcron"'
task syscron
check_sudo_on '/etc/cron.d/labbackup runs the script at 02:30 on weekdays' servera "$V"'grep -Eq "^30 2 \* \* 1-5 root /usr/local/bin/labbackup.sh" /etc/cron.d/labbackup'
task at
check_sudo_on 'An at job is queued' servera "$V"'[ "$(atq | wc -l)" -ge 1 ]'
task timer
check_sudo_on 'labtimer.timer runs daily at 03:00' servera "$V"'grep -q "OnCalendar=.*03:00" /etc/systemd/system/labtimer.timer'
check_sudo_on 'labtimer.timer is enabled' servera "$V"'systemctl is-enabled labtimer.timer'
check_sudo_on 'labtimer.timer is active' servera "$V"'systemctl is-active labtimer.timer'
task tmpfiles
check_sudo_on '/run/lab-tmp exists with mode 750' servera "$V"'[ "$(stat -c %a /run/lab-tmp)" = 750 ]'
check_sudo_on 'The tmpfiles rule is saved' servera "$V"'grep -q "/run/lab-tmp" /etc/tmpfiles.d/lab.conf'

summary
