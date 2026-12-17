#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"
V="D1=$(printf %q "$LAB_DISK1");D2=$(printf %q "$LAB_DISK2");PW=$(printf %q "$LAB_TEST_PASSWORD");SUBNET=$(printf %q "$LAB_SUBNET");DOM=$(printf %q "$LAB_DOMAIN");"

need_hosts servera
info "Grading mock-exam-2"

task users
check_sudo_on 'devs has GID 6000' servera "$V"'[ "$(getent group devs | cut -d: -f3)" = 6000 ]'
check_sudo_on 'dev1 has UID 5001 and dev2 has UID 5002' servera "$V"'[ "$(id -u dev1)" = 5001 ] && [ "$(id -u dev2)" = 5002 ]'
check_sudo_on 'both users are in devs' servera "$V"'id -nG dev1 | tr '\'' '\'' '\''\n'\'' | grep -qx devs && id -nG dev2 | tr '\'' '\'' '\''\n'\'' | grep -qx devs'
check_sudo_on 'both users have a password' servera "$V"'getent shadow dev1 | cut -d: -f2 | grep -q "^[$]" && getent shadow dev2 | cut -d: -f2 | grep -q "^[$]"'
task shared
check_sudo_on '/exam2/shared is root:devs with mode 2770' servera "$V"'[ "$(stat -c %U:%G:%a /exam2/shared)" = root:devs:2770 ]'
task sudo
check_sudo_on 'the sudoers rule is valid' servera "$V"'visudo -cf /etc/sudoers.d/devs'
check_sudo_on 'it names the group devs and the one command' servera "$V"'grep -Eq '\''^%devs[[:space:]]+ALL=.*NOPASSWD:[[:space:]]*/usr/bin/systemctl restart httpd[[:space:]]*$'\'' /etc/sudoers.d/devs'
task pkgs
check_sudo_on 'tmux and lsof are installed' servera "$V"'rpm -q tmux lsof'
task time
check_sudo_on 'the time zone is Europe/London' servera "$V"'[ "$(timedatectl show -p Timezone --value)" = Europe/London ]'
check_sudo_on 'chrony.conf has the server with iburst' servera "$V"'grep -Eq '\''^server[[:space:]]+172.25.250.9[[:space:]]+iburst'\'' /etc/chrony.conf'
check_sudo_on 'chronyd is active and enabled' servera "$V"'systemctl is-active chronyd && systemctl is-enabled chronyd | grep -qx enabled'
task part
check_sudo_on 'the partition is ext4 with label EXAM2 and about 300 MiB' servera "$V"'p=${D1}1; case "$D1" in *[0-9]) p=${D1}p1;; esac; [ "$(blkid -s TYPE -o value "$p")" = ext4 ] && [ "$(blkid -s LABEL -o value "$p")" = EXAM2 ] && s=$(blockdev --getsize64 "$p") && [ "$s" -ge 280000000 ] && [ "$s" -le 330000000 ]'
check_sudo_on 'fstab mounts it by UUID on /exam2/part' servera "$V"'p=${D1}1; case "$D1" in *[0-9]) p=${D1}p1;; esac; u=$(blkid -s UUID -o value "$p"); grep -Eq "^UUID=$u[[:space:]]+/exam2/part[[:space:]]" /etc/fstab'
check_sudo_on 'it is mounted on /exam2/part' servera "$V"'findmnt /exam2/part'
task swap
check_sudo_on 'the swap file is active' servera "$V"'swapon --noheadings --show=NAME | grep -qx /swapfile-exam'
check_sudo_on 'it has mode 600 and 256 MiB' servera "$V"'[ "$(stat -c %a /swapfile-exam)" = 600 ] && [ "$(stat -c %s /swapfile-exam)" -ge 268435456 ]'
check_sudo_on 'fstab has the swap line' servera "$V"'grep -Eq '\''^/swapfile-exam[[:space:]]+none[[:space:]]+swap'\'' /etc/fstab'
task cron
check_sudo_on 'dev1 has the cron job' servera "$V"'crontab -u dev1 -l | grep -Eq '\''^\*/15[[:space:]]+\*[[:space:]]+\*[[:space:]]+\*[[:space:]]+\*[[:space:]]+logger exam2'\'''
task bool
check_sudo_on 'httpd_can_sendmail is on now and permanently' servera "$V"'getsebool httpd_can_sendmail | grep -q -- '\''--> on'\'' && semanage boolean -l | grep '\''^httpd_can_sendmail '\'' | grep -Eq '\''\(on[[:space:]]*,[[:space:]]*on\)'\'''
task fw
check_sudo_on '8081/tcp is open permanently and now' servera "$V"'firewall-cmd --permanent --list-ports | tr '\'' '\'' '\''\n'\'' | grep -qx 8081/tcp && firewall-cmd --list-ports | tr '\'' '\'' '\''\n'\'' | grep -qx 8081/tcp'
check_sudo_on 'ntp is allowed permanently and now' servera "$V"'firewall-cmd --permanent --list-services | tr '\'' '\'' '\''\n'\'' | grep -qx ntp && firewall-cmd --list-services | tr '\'' '\'' '\''\n'\'' | grep -qx ntp'
task hosts
check_sudo_on 'files.example.com resolves to 10.20.40.50' servera "$V"'getent hosts files.example.com | grep -q "^10.20.40.50"'
task nice
check_sudo_on 'sleep 9999 runs as root with niceness 8' servera "$V"'p=$(pgrep -f "[s]leep 9999" | head -1); [ -n "$p" ] && [ "$(ps -o user= -p "$p" | tr -d " ")" = root ] && [ "$(ps -o ni= -p "$p" | tr -d " ")" = 8 ]'

summary
