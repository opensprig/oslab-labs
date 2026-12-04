#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera serverb
info "Grading register-system"

task reg-workstation
check "workstation has a Red Hat system identity" sudo -n subscription-manager identity
task reg-servera
check_sudo_on "servera has a Red Hat system identity" servera 'subscription-manager identity'
task reg-serverb
check_sudo_on "serverb has a Red Hat system identity" serverb 'subscription-manager identity'
task repolist
check "workstation has an enabled repository" bash -c 'dnf -q repolist 2>/dev/null | grep -q .'
check_on "servera has an enabled repository" servera 'dnf -q repolist 2>/dev/null | grep -q .'
check_on "serverb has an enabled repository" serverb 'dnf -q repolist 2>/dev/null | grep -q .'

summary
