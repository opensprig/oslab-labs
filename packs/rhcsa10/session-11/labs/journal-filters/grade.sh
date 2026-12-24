#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading journal-filters"

task unit
check_sudo_on 'sshd.txt has lines from sshd' servera "$V"'grep -qi sshd /home/student/sshd.txt'
task priority
check_sudo_on 'priority.txt has the warning, error and critical test messages' servera "$V"'grep -q '\''labfilter warning three'\'' /home/student/priority.txt && grep -q '\''labfilter error four'\'' /home/student/priority.txt && grep -q '\''labfilter critical five'\'' /home/student/priority.txt'
check_sudo_on 'priority.txt does not have the info message' servera "$V"'! grep -q '\''labfilter info one'\'' /home/student/priority.txt'
task tag
check_sudo_on 'tagged.txt has all five test messages' servera "$V"'[ "$(grep -c '\''labfilter'\'' /home/student/tagged.txt)" -ge 5 ]'
task time
check_sudo_on 'recent.txt has the labfilter messages' servera "$V"'grep -q labfilter /home/student/recent.txt'
task field
check_sudo_on 'mine.txt has the message hello from student' servera "$V"'grep -q '\''hello from student'\'' /home/student/mine.txt'

summary
