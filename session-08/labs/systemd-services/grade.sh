#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading systemd-services"

task labping
check_sudo_on 'labping is active' servera "$V"'systemctl is-active labping'
check_sudo_on 'labping is enabled' servera "$V"'systemctl is-enabled labping'
task httpd
check_sudo_on 'httpd is installed' servera "$V"'rpm -q httpd'
check_sudo_on 'httpd is active' servera "$V"'systemctl is-active httpd'
check_sudo_on 'httpd is enabled' servera "$V"'systemctl is-enabled httpd'
task labold
check_sudo_on 'labold is stopped' servera "$V"'! systemctl is-active labold'
check_sudo_on 'labold is disabled' servera "$V"'! systemctl is-enabled labold'
task mask
check_sudo_on 'labmasked is masked' servera "$V"'[ "$(systemctl is-enabled labmasked)" = masked ]'

summary
