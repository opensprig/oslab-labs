#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading custom-unit"

task unit
check_sudo_on 'the unit file has an ExecStart for labhello.sh' servera "$V"'grep -q '\''^ExecStart=/usr/local/bin/labhello.sh'\'' /etc/systemd/system/labhello.service'
check_sudo_on 'the unit file has an [Install] section with multi-user.target' servera "$V"'grep -q '\''^WantedBy=multi-user.target'\'' /etc/systemd/system/labhello.service'
task start-svc
check_sudo_on 'labhello is active' servera "$V"'systemctl is-active labhello'
task enable
check_sudo_on 'labhello is enabled' servera "$V"'systemctl is-enabled labhello | grep -qx enabled'
task dropin
check_sudo_on 'labhello uses Restart=always' servera "$V"'systemctl show labhello -p Restart --value | grep -qx always'
check_sudo_on 'a drop-in file exists' servera "$V"'ls /etc/systemd/system/labhello.service.d/*.conf'
task test
check_sudo_on 'labhello is active again' servera "$V"'systemctl is-active labhello'
check_sudo_on 'labhello was restarted at least once' servera "$V"'[ "$(systemctl show labhello -p NRestarts --value)" -ge 1 ]'
task save
check_sudo_on 'labhello-unit.txt contains the drop-in setting' servera "$V"'grep -q '\''Restart=always'\'' /home/student/labhello-unit.txt && grep -q '\''ExecStart=/usr/local/bin/labhello.sh'\'' /home/student/labhello-unit.txt'

summary
