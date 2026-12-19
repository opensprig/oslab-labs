#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading rpm-query"

task owner
check_sudo_on 'pkg-owner.txt names the package that owns /usr/bin/passwd' servera "$V"'o=$(rpm -qf --qf "%{NAME}" /usr/bin/passwd); grep -Eqi "(^|[[:space:]:])${o}([-[:space:]]|$)" /home/student/pkg-owner.txt'
task config
check_sudo_on 'sshd-files.txt lists /etc/ssh/sshd_config' servera "$V"'grep -qx /etc/ssh/sshd_config /home/student/sshd-files.txt'
task version
check_sudo_on 'bash-version.txt holds the version of bash' servera "$V"'v=$(rpm -q --qf "%{VERSION}" bash); [ "$(tr -d "[:space:]" < /home/student/bash-version.txt)" = "$v" ]'
task verify
check_sudo_on 'verify.txt reports /etc/logrotate.conf as changed' servera "$V"'grep -q '\''/etc/logrotate.conf'\'' /home/student/verify.txt'
task restore
check_sudo_on 'the lab edit line is gone from logrotate.conf' servera "$V"'! grep -q '\''# lab edit'\'' /etc/logrotate.conf'
task files
check_sudo_on 'tree-files.txt lists /usr/bin/tree' servera "$V"'grep -qx /usr/bin/tree /home/student/tree-files.txt'
task signature
check_sudo_on 'tree-check.txt reports OK' servera "$V"'grep -qi '\'' OK'\'' /home/student/tree-check.txt'

summary
