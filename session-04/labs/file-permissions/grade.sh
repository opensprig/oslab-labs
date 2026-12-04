#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading file-permissions"

task members
check_sudo_on 'pat is in group project' servera "$V"'id -nG pat | tr " " "\n" | grep -qx project'
check_sudo_on 'sam is in group project' servera "$V"'id -nG sam | tr " " "\n" | grep -qx project'
task dir
check_sudo_on '/srv/project is root:project' servera "$V"'[ "$(stat -c %U:%G /srv/project)" = root:project ]'
check_sudo_on '/srv/project has mode 2770' servera "$V"'[ "$(stat -c %a /srv/project)" = 2770 ]'
task notes
check_sudo_on 'notes.txt has group project and mode 640' servera "$V"'[ "$(stat -c %G:%a /srv/project/notes.txt)" = project:640 ]'
task script
check_sudo_on 'run.sh is root:project with mode 750' servera "$V"'[ "$(stat -c %U:%G:%a /srv/project/run.sh)" = root:project:750 ]'
task shared
check_sudo_on '/srv/shared has mode 1777' servera "$V"'[ "$(stat -c %a /srv/shared)" = 1777 ]'
task umask
check_sudo_on 'sam has umask 027 in .bashrc' servera "$V"'grep -q "^umask 027" /home/sam/.bashrc'
task verify
check_sudo_on 'New files made by pat inherit group project' servera "$V"'sudo -u pat touch /srv/project/.gradecheck && [ "$(stat -c %G /srv/project/.gradecheck)" = project ]; rc=$?; rm -f /srv/project/.gradecheck; exit $rc'

summary
