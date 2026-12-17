#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading process-priority"

task top
check_sudo_on 'top-cpu.pid holds the PID of labburn-a' servera "$V"'p=$(tr -d "[:space:]" < /home/student/top-cpu.pid); ps -p "$p" -o args= | grep -q labburn-a'
task nice10
check_sudo_on 'sleep 4001 runs with niceness 10' servera "$V"'p=$(pgrep -u student -f "[s]leep 4001" | head -1); [ -n "$p" ] && [ "$(ps -o ni= -p "$p" | tr -d " ")" = 10 ]'
task renice-b
check_sudo_on 'labburn-b has niceness 19' servera "$V"'[ "$(ps -o ni= -p "$(pgrep -x labburn-b | head -1)" | tr -d " ")" = 19 ]'
task renice-c
check_sudo_on 'labburn-c has niceness -5' servera "$V"'[ "$(ps -o ni= -p "$(pgrep -x labburn-c | head -1)" | tr -d " ")" = -5 ]'
task load
check_sudo_on 'load.txt shows the load average' servera "$V"'grep -q '\''load average'\'' /home/student/load.txt'
task kill-a
check_sudo_on 'labburn-a is gone' servera "$V"'! pgrep -x labburn-a'
check_sudo_on 'labburn-b and labburn-c are still running' servera "$V"'pgrep -x labburn-b && pgrep -x labburn-c'

summary
