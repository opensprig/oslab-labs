#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading mock-exam-3"

task auditor
check_sudo_on 'auditor has UID 6100 and the nologin shell' servera "$V"'[ "$(id -u auditor)" = 6100 ] && [ "$(getent passwd auditor | cut -d: -f7)" = /sbin/nologin ]'
check_sudo_on 'its maximum password age is 45 days' servera "$V"'[ "$(getent shadow auditor | cut -d: -f5)" = 45 ]'
task journal
check_sudo_on '/var/log/journal exists and holds this machine'\''s journal' servera "$V"'test -d /var/log/journal && ls -d /var/log/journal/*/ >/dev/null 2>&1'
task web
check_sudo_on 'httpd is active and enabled' servera "$V"'systemctl is-active httpd && systemctl is-enabled httpd | grep -qx enabled'
check_sudo_on 'the page is served on port 8083' servera "$V"'curl -s http://localhost:8083/ | grep -q "exam3 site"'
check_sudo_on 'SELinux is enforcing' servera "$V"'[ "$(getenforce)" = Enforcing ]'
check_sudo_on 'the firewall allows 8083/tcp permanently' servera "$V"'firewall-cmd --permanent --list-ports | tr '\'' '\'' '\''\n'\'' | grep -qx 8083/tcp'
check_sudo_on 'the web content has the label httpd_sys_content_t' servera "$V"'ls -Z /exam3/site/index.html | grep -q httpd_sys_content_t'
task lv
check_sudo_on 'the volume group vgexam3 and the volume data exist' servera "$V"'lvs vgexam3/data >/dev/null 2>&1'
check_sudo_on 'the volume is mounted on /exam3/data as XFS' servera "$V"'[ "$(findmnt -n -o FSTYPE /exam3/data)" = xfs ]'
check_sudo_on 'fstab mounts it' servera "$V"'grep -Eq '\''^(/dev/vgexam3/data|/dev/mapper/vgexam3-data)[[:space:]]+/exam3/data[[:space:]]+xfs'\'' /etc/fstab'
task extend
check_sudo_on 'the volume is 450 MiB' servera "$V"'[ "$(lvs --noheadings --nosuffix --units m -o lv_size vgexam3/data | tr -d " " | cut -d. -f1)" = 450 ]'
check_sudo_on 'the file system is larger than 400 MiB' servera "$V"'[ "$(df -m --output=size /exam3/data | tail -1 | tr -d " ")" -ge 400 ]'
task tar
check_sudo_on 'the archive exists and holds sshd_config' servera "$V"'tar tzf /exam3/backup.tar.gz | grep -q '\''etc/ssh/sshd_config'\'''
task find
check_sudo_on 'the list includes exam3-note.txt' servera "$V"'grep -qx /home/student/exam3-note.txt /exam3/student-files.txt'
task bool
check_sudo_on 'httpd_can_network_connect_db is on now and permanently' servera "$V"'getsebool httpd_can_network_connect_db | grep -q -- '\''--> on'\'' && semanage boolean -l | grep '\''^httpd_can_network_connect_db '\'' | grep -Eq '\''\(on[[:space:]]*,[[:space:]]*on\)'\'''
task hosts
check_sudo_on 'exam3.example.com resolves to 10.30.30.30' servera "$V"'getent hosts exam3.example.com | grep -q "^10.30.30.30"'
task nice
check_sudo_on 'sleep 7777 runs as root with niceness 5' servera "$V"'p=$(pgrep -f "[s]leep 7777" | head -1); [ -n "$p" ] && [ "$(ps -o user= -p "$p" | tr -d " ")" = root ] && [ "$(ps -o ni= -p "$p" | tr -d " ")" = 5 ]'
task service
check_sudo_on 'exam3.service is active and enabled' servera "$V"'systemctl is-active exam3 && systemctl is-enabled exam3 | grep -qx enabled'
check_sudo_on 'it runs sleep 100000' servera "$V"'systemctl show exam3 -p ExecStart --value | grep -q '\''sleep 100000'\'''
task umask
check_sudo_on 'exam3.sh sets umask 027' servera "$V"'grep -Eq '\''^umask[[:space:]]+0?27'\'' /etc/profile.d/exam3.sh'

summary
