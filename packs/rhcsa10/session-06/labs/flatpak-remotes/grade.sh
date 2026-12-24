#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading flatpak-remotes"

task system
check_sudo_on 'the system remote flathub exists' servera "$V"'flatpak remotes --system --show-disabled | grep -q '\''^flathub'\'''
task user
check_sudo_on 'the user remote flathub-user was added (shown in remotes.txt)' servera "$V"'grep -Eq '\''^flathub-user[[:space:]].*user'\'' /home/student/remotes.txt'
task search
check_sudo_on 'search.txt has at least one application ID' servera "$V"'grep -Eq '\''^[A-Za-z0-9_-]+\.[A-Za-z0-9_.-]+'\'' /home/student/search.txt'
check_sudo_on 'the results include a calculator' servera "$V"'grep -qi calculator /home/student/search.txt'
task details
check_sudo_on 'remotes.txt shows flathub and its URL' servera "$V"'grep -q '\''flathub'\'' /home/student/remotes.txt && grep -q '\''dl.flathub.org'\'' /home/student/remotes.txt'
task disable
check_sudo_on 'the system remote flathub is disabled' servera "$V"'flatpak remotes --system --show-disabled --columns=name,options | grep '\''^flathub'\'' | grep -q disabled'
task delete
check_sudo_on 'the user remote flathub-user is gone' servera "$V"'! sudo -u student -H flatpak remotes --user | grep -q '\''^flathub-user'\'''

summary
