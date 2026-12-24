#!/usr/bin/env bash
# Offline tests of session-00-environment/bootstrap/fix-node.sh (what `oslab doctor` fixes on a VM). System commands
# are stand-ins in a temporary folder and /etc is a copy (OSLAB_FIX_ETC), so nothing on this machine changes.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FIX="$(dirname "$HERE")/packs/rhcsa10/session-00-environment/bootstrap/fix-node.sh"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
failures=0
check() { if eval "$2"; then echo "  ok   $1"; else echo "  FAIL $1"; failures=$((failures + 1)); fi; }

mkdir -p "$W/bin"
stub() { printf '#!/bin/bash\n%s\n' "$2" > "$W/bin/$1"; chmod +x "$W/bin/$1"; }
S="$W/state"
stub runuser   '[ -f '"$S"'/nopasswd ] || grep -qs "NOPASSWD: ALL" "$OSLAB_FIX_ETC"/sudoers.d/*'
stub visudo    'exit 0'
stub ip        'case "$*" in "-o -4 addr show") for a in $(cat '"$S"'/addrs); do echo "2: ens160 inet $a/24 brd x scope global ens160"; done ;;
  "-o -4 route show default") echo "default via 192.168.122.1 dev ens160 proto dhcp" ;;
  "addr add "*) echo "${3%/*}" >> '"$S"'/addrs ;; esac'
stub nmcli     'case "$1 $2" in "-g GENERAL.CONNECTION") echo lab ;; "connection modify") a="${5#+}"; echo "${a%/*}" >> '"$S"'/addrs ;; "device reapply") exit 0 ;; esac'
stub hostname  'cat '"$S"'/hostname'
stub hostnamectl '[ "$1" = set-hostname ] && echo "$2" > '"$S"'/hostname'
stub getenforce 'cat '"$S"'/selinux'
stub setenforce '[ "$1" = 1 ] && echo Enforcing > '"$S"'/selinux'
stub systemctl 'case "$1" in cat) exit 0 ;; is-active|is-enabled) [ -f '"$S"'/chrony ] ;; enable) touch '"$S"'/chrony ;; esac'

fresh() {  # a VM with everything wrong
  rm -rf "$S" "$W/etc"; mkdir -p "$S" "$W/etc/sudoers.d" "$W/etc/selinux"
  echo "192.168.122.50" > "$S/addrs"; echo "localhost.localdomain" > "$S/hostname"; echo Permissive > "$S/selinux"
  printf '127.0.0.1 localhost\n' > "$W/etc/hosts"; printf 'SELINUX=permissive\nSELINUXTYPE=targeted\n' > "$W/etc/selinux/config"
}
run() { PATH="$W/bin:$PATH" OSLAB_FIX_ETC="$W/etc" LAB_USER=root bash "$FIX" "$@" 2>&1; }

echo "=== a workstation with everything wrong"
fresh
out="$(OSLAB_LOCAL=yes run workstation)"
check "passwordless sudo added" 'grep -q "root ALL=(ALL) NOPASSWD: ALL" "$W/etc/sudoers.d/root" && [[ "$out" == *"can use sudo without a password"* ]]'
check "lab address added beside the NAT address" 'grep -qx 172.25.250.9 "$S/addrs" && grep -qx 192.168.122.50 "$S/addrs"'
check "host name set" '[ "$(cat "$S/hostname")" = workstation.lab.example.com ]'
check "three names in /etc/hosts" 'grep -q "^172.25.250.10  servera.lab.example.com servera$" "$W/etc/hosts" && grep -q "^127.0.0.1 localhost$" "$W/etc/hosts"'
check "SELinux enforcing now and after a restart" '[ "$(cat "$S/selinux")" = Enforcing ] && grep -qx SELINUX=enforcing "$W/etc/selinux/config"'
check "chronyd started" '[ -f "$S/chrony" ]'
check "each change is listed" '[ "$(grep -c "\[ FIXED \]" <<<"$out")" = 7 ]'
out="$(OSLAB_LOCAL=yes run workstation)"
check "a second run changes nothing" '[[ "$out" == *"workstation: nothing to change"* ]]'

echo "=== the kickstart's /etc/hosts lines are already right"
fresh; echo Enforcing > "$S/selinux"; touch "$S/nopasswd" "$S/chrony"; echo "172.25.250.10" >> "$S/addrs"; echo servera.lab.example.com > "$S/hostname"
printf 'SELINUX=enforcing\n' > "$W/etc/selinux/config"
printf '127.0.0.1 localhost\n172.25.250.9   workstation.lab.example.com workstation\n172.25.250.10  servera.lab.example.com servera\n172.25.250.11  serverb.lab.example.com serverb\n' > "$W/etc/hosts"
before="$(cat "$W/etc/hosts")"
out="$(run servera)"
check "nothing to change, file untouched" '[[ "$out" == *"servera: nothing to change"* ]] && [ "$(cat "$W/etc/hosts")" = "$before" ]'

echo "=== servera reached without its lab address"
fresh; out="$(run servera)"
check "says to run configure-network.sh on its console" '[[ "$out" == *"TODO ] servera: this VM does not have its lab address 172.25.250.10"* ]]'
check "does not rename a VM that may be another one" '[ "$(cat "$S/hostname")" = localhost.localdomain ]'

echo "=== the one-VM lab: the network is not changed"
fresh; out="$(OSLAB_LOCAL=yes SERVERA_IP=192.168.122.50 WORKSTATION_IP=192.168.122.50 SERVERB_IP=192.168.122.50 run single)"
check "no address is added" '[ "$(cat "$S/addrs")" = 192.168.122.50 ]'
check "all three names point to this VM's own address" '[ "$(grep -c "^192.168.122.50 " "$W/etc/hosts")" = 3 ] && [[ "$out" == *"point to this VM (192.168.122.50)"* ]]'
check "host name servera" '[ "$(cat "$S/hostname")" = servera.lab.example.com ]'
check "oslab remembers the one-VM lab" 'grep -q "LAB_MODE:=single" "$W/etc/oslab.env"'
check "nothing about configure-network.sh" '[[ "$out" != *configure-network* ]]'
fresh; out="$(OSLAB_LOCAL=yes SERVERA_IP=10.9.9.9 run single)"
check "an address the VM does not have: a TODO, and still no network change" '[[ "$out" == *"TODO ] servera: this VM does not have the address 10.9.9.9"* ]] && [ "$(cat "$S/addrs")" = 192.168.122.50 ]'

echo "=== a sudo rule someone wrote stays"
fresh; printf 'root ALL=(ALL) ALL\n' > "$W/etc/sudoers.d/root"; out="$(OSLAB_LOCAL=yes run workstation)"
check "their file is kept and ours is read after it" 'grep -qx "root ALL=(ALL) ALL" "$W/etc/sudoers.d/root" && grep -q NOPASSWD "$W/etc/sudoers.d/zz-oslab-root"'

echo "=== SELinux disabled needs a person"
fresh; echo Disabled > "$S/selinux"; out="$(OSLAB_LOCAL=yes run workstation)"
check "says how (relabel and restart)" '[[ "$out" == *"SELinux is disabled"*"autorelabel"* ]] && [ "$(cat "$S/selinux")" = Disabled ]'

if [ "$failures" -eq 0 ]; then echo "ALL FIX-NODE TESTS PASSED"; else echo "$failures FAILURE(S)"; exit 1; fi
