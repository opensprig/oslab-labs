#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading rsyslog-rules"

task all
check_sudo_on 'lab6.conf sends local6.* to /var/log/lab6.log' servera "$V"'grep -Eq '\''^local6\.\*[[:space:]]+/var/log/lab6.log'\'' /etc/rsyslog.d/lab6.conf'
task err
check_sudo_on 'lab6.conf has the local6.err rule' servera "$V"'grep -Eq '\''^local6\.err[[:space:]]+/var/log/lab6-err.log'\'' /etc/rsyslog.d/lab6.conf'
task test
check_sudo_on 'lab6.log has both messages' servera "$V"'grep -q '\''lab6 info message'\'' /var/log/lab6.log && grep -q '\''lab6 error message'\'' /var/log/lab6.log'
check_sudo_on 'lab6-err.log has only the error message' servera "$V"'grep -q '\''lab6 error message'\'' /var/log/lab6-err.log && ! grep -q '\''lab6 info message'\'' /var/log/lab6-err.log'
task rotate
check_sudo_on 'the logrotate file names lab6.log and rotates weekly' servera "$V"'grep -q '\''/var/log/lab6.log'\'' /etc/logrotate.d/lab6 && grep -Eq '\''^[[:space:]]*weekly'\'' /etc/logrotate.d/lab6'
check_sudo_on 'it keeps 4 rotations' servera "$V"'grep -Eq '\''^[[:space:]]*rotate[[:space:]]+4'\'' /etc/logrotate.d/lab6'

summary
