#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading job-control"

task nohup
check_sudo_on 'sleep 3001 is running as student' servera "$V"'pgrep -u student -f '\''[s]leep 3001'\'''
task suspend
check_sudo_on 'sleep 3002 exists and is not stopped' servera "$V"'p=$(pgrep -u student -f "[s]leep 3002" | head -1); [ -n "$p" ] && ! ps -o stat= -p "$p" | grep -q "^T"'
task stop-student
check_sudo_on 'student has no labsleep process' servera "$V"'! pgrep -u student -x labsleep'
check_sudo_on 'sleep 3001 is still running' servera "$V"'pgrep -u student -f '\''[s]leep 3001'\'''
task stop-tester
check_sudo_on 'tester has no running processes' servera "$V"'! pgrep -u tester'
check_sudo_on 'the account tester still exists' servera "$V"'id tester'
task signals
check_sudo_on 'signals.txt holds 15, 9 and 1' servera "$V"'[ "$(tr "\n" " " < /home/student/signals.txt | xargs)" = "15 9 1" ]'

summary
