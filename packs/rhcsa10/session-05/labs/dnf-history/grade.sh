#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading dnf-history"

task provides
check_sudo_on 'semanage-pkg.txt names policycoreutils-python-utils' servera "$V"'grep -q '\''policycoreutils-python-utils'\'' /home/student/semanage-pkg.txt'
task install
check_sudo_on 'zip and unzip were installed together in one transaction' servera "$V"'found=0; for i in $(dnf history list 2>/dev/null | awk "\$1 ~ /^[0-9]+\$/ {print \$1}"); do o=$(dnf history info "$i" 2>/dev/null); if echo "$o" | grep -Eq "Install[[:space:]]+zip-" && echo "$o" | grep -Eq "Install[[:space:]]+unzip-"; then found=1; break; fi; done; [ "$found" = 1 ]'
task txn
check_sudo_on 'zip-txn.txt holds the ID of the transaction that installed zip' servera "$V"'n=$(tr -d "[:space:]" < /home/student/zip-txn.txt); echo "$n" | grep -Eq "^[0-9]+$" && dnf history info "$n" 2>/dev/null | grep -Eq "Install[[:space:]]+zip-"'
task undo
check_sudo_on 'zip is removed' servera "$V"'! rpm -q zip'
check_sudo_on 'unzip is removed' servera "$V"'! rpm -q unzip'
task local
check_sudo_on 'tree is installed' servera "$V"'rpm -q tree'
task repos
check_sudo_on 'repos.txt lists the BaseOS repository' servera "$V"'grep -qi baseos /home/student/repos.txt'

summary
