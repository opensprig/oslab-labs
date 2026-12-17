#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading nmcli-connection"

task add
check_sudo_on 'the connection labdummy exists as type dummy' servera "$V"'[ "$(nmcli -g connection.type connection show labdummy)" = dummy ]'
check_sudo_on 'labdummy has the address 10.99.0.10/24 and a manual method' servera "$V"'nmcli -g ipv4.addresses connection show labdummy | grep -q "10.99.0.10/24" && [ "$(nmcli -g ipv4.method connection show labdummy)" = manual ]'
task dns
check_sudo_on 'labdummy uses the DNS server 10.99.0.53' servera "$V"'nmcli -g ipv4.dns connection show labdummy | grep -q 10.99.0.53'
check_sudo_on 'labdummy has the search domain lab.example.com' servera "$V"'nmcli -g ipv4.dns-search connection show labdummy | grep -q lab.example.com'
task second
check_sudo_on 'labdummy has both addresses' servera "$V"'a=$(nmcli -g ipv4.addresses connection show labdummy); echo "$a" | grep -q "10.99.0.10/24" && echo "$a" | grep -q "10.99.0.11/24"'
task up
check_sudo_on 'dummy0 has the address 10.99.0.10' servera "$V"'ip -4 addr show dummy0 | grep -q '\''10.99.0.10/'\'''
check_sudo_on 'dummy0 has the address 10.99.0.11' servera "$V"'ip -4 addr show dummy0 | grep -q '\''10.99.0.11/'\'''
task auto
check_sudo_on 'labdummy does not autoconnect' servera "$V"'[ "$(nmcli -g connection.autoconnect connection show labdummy)" = no ]'
task save
check_sudo_on 'nm-show.txt shows the address' servera "$V"'grep -q '\''10.99.0.10'\'' /home/student/nm-show.txt'

summary
