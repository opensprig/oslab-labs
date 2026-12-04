#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading mock-exam"

task user
check_sudo_on 'examuser exists with UID 4000' servera "$V"'[ "$(id -u examuser)" = 4000 ]'
check_sudo_on 'examuser has a password' servera "$V"'passwd -S examuser | awk "{print \$2}" | grep -qx PS'
task group
check_sudo_on 'examuser is in examteam' servera "$V"'id -nG examuser | tr " " "\n" | grep -qx examteam'
task dir
check_sudo_on '/exam/data is root:examteam with mode 2770' servera "$V"'[ "$(stat -c %U:%G:%a /exam/data)" = root:examteam:2770 ]'
task pkgs
check_sudo_on 'tree and rsync are installed' servera "$V"'rpm -q tree rsync'
task httpd
check_sudo_on 'httpd is active and enabled' servera "$V"'systemctl is-active httpd && systemctl is-enabled httpd'
task fw
check_sudo_on 'The firewall allows http permanently' servera "$V"'firewall-cmd --permanent --list-services | grep -qw http'
task fcontext
check_sudo_on '/exam/web has a default label rule' servera "$V"'semanage fcontext -l | grep -F "/exam/web(/.*)?" | grep -q httpd_sys_content_t'
check_sudo_on '/exam/web/index.html is labeled httpd_sys_content_t' servera "$V"'ls -Z /exam/web/index.html | grep -q httpd_sys_content_t'
task cron
check_sudo_on 'examuser has the 04:00 cron job' servera "$V"'crontab -l -u examuser | grep -Eq "^0 4 \* \* \* .*date"'
task tz
check_sudo_on 'The time zone is Asia/Riyadh' servera "$V"'[ "$(timedatectl show -p Timezone --value)" = Asia/Riyadh ]'
task hosts
check_sudo_on 'intranet.example.com resolves to 10.20.30.40' servera "$V"'getent hosts intranet.example.com | grep -q 10.20.30.40'
task lv
check_sudo_on 'lvexam is mounted on /exam/lv as XFS' servera "$V"'[ "$(findmnt -no FSTYPE /exam/lv)" = xfs ]'
check_sudo_on 'lvexam is at least 190 MB' servera "$V"'[ "$(lvs --noheadings --nosuffix --units m -o lv_size vgexam/lvexam | tr -d " " | cut -d. -f1)" -ge 190 ]'
check_sudo_on 'fstab has the lvexam entry' servera "$V"'grep -Eq "^/dev/(vgexam/lvexam|mapper/vgexam-lvexam) +/exam/lv +xfs" /etc/fstab'

summary
