#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading rsyslog-journal"

task rule
check_sudo_on 'rsyslog is active' servera "$V"'systemctl is-active rsyslog'
task logger find
check_sudo_on 'journal-find.txt contains lab-start-ok' servera "$V"'grep -q lab-start-ok /home/student/journal-find.txt'
task rule
check_sudo_on 'The rule file maps local5' servera "$V"'grep -Eq "^local5\..* +/var/log/lab5.log" /etc/rsyslog.d/lab.conf'
task test
check_sudo_on 'lab5.log contains hello lab5' servera "$V"'grep -q "hello lab5" /var/log/lab5.log'
task errors
check_sudo_on 'errors.txt exists' servera "$V"'test -f /home/student/errors.txt'

summary
