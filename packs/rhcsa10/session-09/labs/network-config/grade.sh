#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading network-config"

task add
check_sudo_on 'labnet connection exists' servera "$V"'nmcli -g connection.id connection show labnet | grep -qx labnet'
check_sudo_on 'labnet uses interface dummy1' servera "$V"'[ "$(nmcli -g connection.interface-name connection show labnet)" = dummy1 ]'
task second
check_sudo_on 'labnet has both addresses configured' servera "$V"'nmcli -g ipv4.addresses connection show labnet | grep -q 10.99.0.1/24 && nmcli -g ipv4.addresses connection show labnet | grep -q 10.99.0.2/24'
task dns
check_sudo_on 'DNS server 10.99.0.53 is set' servera "$V"'nmcli -g ipv4.dns connection show labnet | grep -q 10.99.0.53'
check_sudo_on 'Search domain lab.example.com is set' servera "$V"'nmcli -g ipv4.dns-search connection show labnet | grep -q lab.example.com'
task up
check_sudo_on 'Both addresses are active on dummy1' servera "$V"'ip -4 addr show dummy1 | grep -q 10.99.0.1/24 && ip -4 addr show dummy1 | grep -q 10.99.0.2/24'
task hosts
check_sudo_on 'app.lab.example.com resolves to 10.99.0.10' servera "$V"'getent hosts app.lab.example.com | grep -q 10.99.0.10'
check_sudo_on 'The short name app also resolves' servera "$V"'getent hosts app | grep -q 10.99.0.10'

summary
