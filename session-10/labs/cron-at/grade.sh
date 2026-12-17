#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading cron-at"

task user-cron
check_sudo_on 'the student crontab has the 02:30 weekday entry' servera "$V"'crontab -u student -l | grep -Eq '\''^30[[:space:]]+2[[:space:]]+\*[[:space:]]+\*[[:space:]]+(1-5|Mon-Fri)[[:space:]]+/home/student/backup.sh'\'''
task system-cron
check_sudo_on '/etc/cron.d/labreport runs labreport.sh as root at 06:00' servera "$V"'grep -Eq '\''^0[[:space:]]+6[[:space:]]+\*[[:space:]]+\*[[:space:]]+\*[[:space:]]+root[[:space:]]+/usr/local/bin/labreport.sh'\'' /etc/cron.d/labreport'
task at-job
check_sudo_on 'an at job for student will create at-ran' servera "$V"'for j in $(atq | awk "{print \$1}"); do at -c $j | grep -q "at-ran" && exit 0; done; exit 1'
task at-remove
check_sudo_on 'the oldjob.done job is gone' servera "$V"'for j in $(atq | awk "{print \$1}"); do at -c $j | grep -q "oldjob.done" && exit 1; done; exit 0'
check_sudo_on 'the at-ran job is still queued' servera "$V"'for j in $(atq | awk "{print \$1}"); do at -c $j | grep -q "at-ran" && exit 0; done; exit 1'

summary
