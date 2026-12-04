#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera
info "Checking user-accounts on servera"

task maria
check_sudo_on "maria exists with UID 3001" servera '[ "$(id -u maria)" = "3001" ]'
check_sudo_on "maria comment is Maria Lopez" servera '[ "$(getent passwd maria | cut -d: -f5)" = "Maria Lopez" ]'
check_sudo_on "maria shell is /bin/bash" servera '[ "$(getent passwd maria | cut -d: -f7)" = "/bin/bash" ]'
check_sudo_on "maria has a home directory" servera 'test -d /home/maria'
task svc
check_sudo_on "svc-backup exists with a system UID (below 1000)" servera '[ "$(id -u svc-backup)" -lt 1000 ]'
check_sudo_on "svc-backup cannot log in (nologin shell)" servera '[ "$(getent passwd svc-backup | cut -d: -f7)" = "/sbin/nologin" ]'
task tom-change
check_sudo_on "tom comment is Tom Baker" servera '[ "$(getent passwd tom | cut -d: -f5)" = "Tom Baker" ]'
check_sudo_on "tom shell is /bin/sh" servera '[ "$(getent passwd tom | cut -d: -f7)" = "/bin/sh" ]'
task tom-lock
check_sudo_on "tom account is locked" servera 'passwd -S tom | awk "{print \$2}" | grep -qx LK'
task temp1
check_sudo_on "temp1 user is removed" servera '! id temp1'
check_sudo_on "temp1 home directory is removed" servera '! test -d /home/temp1'

summary
