#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera serverb
info "Grading register-system"

# A registered system has a consumer certificate: `subscription-manager register` (or `rhc connect`) writes it and
# `unregister` removes it. Checking the file needs no network and no password, unlike `subscription-manager identity`,
# which asks Red Hat's servers and needs root. The directory is readable by everyone; sudo is tried first anyway.
REG='sudo -n test -s /etc/pki/consumer/cert.pem 2>/dev/null || test -s /etc/pki/consumer/cert.pem'
task reg-workstation
check "workstation has a Red Hat system identity" bash -c "$REG"
task reg-servera
check_on "servera has a Red Hat system identity" servera "$REG"
task reg-serverb
check_on "serverb has a Red Hat system identity" serverb "$REG"
task repolist
check "workstation has an enabled repository" bash -c 'dnf -q repolist 2>/dev/null | grep -q .'
check_on "servera has an enabled repository" servera 'dnf -q repolist 2>/dev/null | grep -q .'
check_on "serverb has an enabled repository" serverb 'dnf -q repolist 2>/dev/null | grep -q .'

summary
