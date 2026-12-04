#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading process-control"

task find
check_sudo_on 'hog.pid holds the PID of labhog.sh' servera "$V"'[ -s /home/student/hog.pid ] && ps -p "$(cat /home/student/hog.pid)" -o args= | grep -q labhog'
task renice
check_sudo_on 'labhog.sh has niceness 15' servera "$V"'[ "$(ps -o ni= -p "$(cat /home/student/hog.pid)" | tr -d " ")" = 15 ]'
task stop
check_sudo_on 'labhog.sh is stopped (state T)' servera "$V"'ps -o stat= -p "$(cat /home/student/hog.pid)" | grep -q "^T"'
task term
check_sudo_on 'sleep 7777 is gone' servera "$V"'! pgrep -f "[s]leep 7777"'
task nohup
check_sudo_on 'sleep 6666 is running' servera "$V"'pgrep -f "[s]leep 6666"'
check_sudo_on 'sleep 6666 has niceness 10' servera "$V"'[ "$(ps -o ni= -p "$(pgrep -f "[s]leep 6666" | head -1)" | tr -d " ")" = 10 ]'

summary
