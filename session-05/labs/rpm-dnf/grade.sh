#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading rpm-dnf"

task owner
check_sudo_on 'owner.txt names the openssh-server package' servera "$V"'grep -q openssh-server /home/student/owner.txt'
task repo
check_sudo_on 'lab-local.repo exists with the right baseurl' servera "$V"'grep -q "baseurl=file:///var/lab-repo" /etc/yum.repos.d/lab-local.repo'
task repolist
check_sudo_on 'lab-local repository is enabled' servera "$V"'dnf repolist --enabled | grep -q lab-local'
task tree
check_sudo_on 'tree is installed' servera "$V"'rpm -q tree'
task lsof
check_sudo_on 'lsof is installed' servera "$V"'rpm -q lsof'

summary
