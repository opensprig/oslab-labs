#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera
info "Checking superuser-access on servera"

task wheel devuser-ok
check_sudo_on "devuser is a member of wheel" servera 'id -nG devuser | tr " " "\n" | grep -qx wheel'
task wheel
check_sudo_on "devuser keeps its own group" servera 'id -nG devuser | tr " " "\n" | grep -qx devuser'
task opsuser-file
check_sudo_on "opsuser is NOT in wheel" servera '! id -nG opsuser | tr " " "\n" | grep -qx wheel'
check_sudo_on "/etc/sudoers.d/opsuser exists" servera 'test -f /etc/sudoers.d/opsuser'
check_sudo_on "sudoers file is valid" servera 'visudo -cf /etc/sudoers.d/opsuser'
check_sudo_on "sudoers file mode is 0440" servera '[ "$(stat -c %a /etc/sudoers.d/opsuser)" = "440" ]'
task opsuser-test
check_sudo_on "opsuser may run systemctl status sshd" servera 'sudo -l -U opsuser | grep -q "systemctl status sshd"'
check_sudo_on "opsuser may NOT run every command" servera '! sudo -l -U opsuser | grep -Eq "\(ALL(:ALL)?\) +(NOPASSWD: *)?ALL$"'

summary
