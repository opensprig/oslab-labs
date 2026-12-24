#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading shared-groups"

task groups
check_sudo_on 'sales exists with GID 40001' servera "$V"'[ "$(getent group sales | cut -d: -f3)" = 40001 ]'
check_sudo_on 'support exists (or was already renamed to helpdesk)' servera "$V"'getent group support || getent group helpdesk'
task members
check_sudo_on 'anna is in sales' servera "$V"'id -nG anna | tr '\'' '\'' '\''\n'\'' | grep -qx sales'
check_sudo_on 'omar is in sales' servera "$V"'id -nG omar | tr '\'' '\'' '\''\n'\'' | grep -qx sales'
task primary
check_sudo_on 'the primary group of kate is support (or helpdesk after the rename)' servera "$V"'g=$(id -gn kate); [ "$g" = support ] || [ "$g" = helpdesk ]'
task directory
check_sudo_on '/srv/sales has group sales and mode 770' servera "$V"'[ "$(stat -c "%G %a" /srv/sales)" = "sales 770" ]'
check_sudo_on 'anna can write in /srv/sales' servera "$V"'sudo -u anna test -w /srv/sales'
check_sudo_on 'kate cannot enter /srv/sales' servera "$V"'test -d /srv/sales && ! sudo -u kate test -x /srv/sales'
task rename
check_sudo_on 'the group helpdesk exists and support does not' servera "$V"'getent group helpdesk && ! getent group support'
check_sudo_on 'the primary group of kate is helpdesk' servera "$V"'[ "$(id -gn kate)" = helpdesk ]'
task delete
check_sudo_on 'oldteam is gone' servera "$V"'! getent group oldteam'

summary
