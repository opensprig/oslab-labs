#!/usr/bin/env bash
# Offline tests of the doctor helpers: the /etc/hosts plan it shows, and reaching a VM by another address.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"
export OSLAB_ROOT="$ROOT" HOME="$(mktemp -d)"
trap 'rm -rf "$HOME"' EXIT
failures=0
WORK_IP="$HOME/ip-stubs"
check() { if eval "$2"; then echo "  ok   $1"; else echo "  FAIL $1"; failures=$((failures + 1)); fi; }

echo "=== hosts plan, three VMs"
out="$(bash -c '. "$OSLAB_ROOT/lib/common.sh"; . "$OSLAB_ROOT/lib/doctor.sh"; hosts_plan')"
check "three lines" '[ "$(printf "%s\n" "$out" | wc -l)" = 3 ]'
check "workstation line" '[[ "$out" == *"172.25.250.9"*"workstation.lab.example.com workstation"* ]]'
check "servera and serverb lines" '[[ "$out" == *"172.25.250.10"*"servera.lab.example.com servera"* ]] && [[ "$out" == *"172.25.250.11"*"serverb.lab.example.com serverb"* ]]'

echo "=== hosts plan follows the settings"
out="$(LAB_SUBNET=10.0.0 LAB_DOMAIN=lab.test bash -c '. "$OSLAB_ROOT/lib/common.sh"; . "$OSLAB_ROOT/lib/doctor.sh"; hosts_plan')"
check "changed subnet and domain" '[[ "$out" == *"10.0.0.9"*"workstation.lab.test workstation"* ]]'

echo "=== hosts plan, one-VM lab"
out="$(LAB_MODE=single SERVERA_IP=172.25.250.10 bash -c '. "$OSLAB_ROOT/lib/common.sh"; . "$OSLAB_ROOT/lib/doctor.sh"; hosts_plan')"
check "all three names on servera's address" '[ "$(printf "%s\n" "$out" | grep -c "172.25.250.10")" = 3 ]'

echo "=== one-VM lab: the address is the VM's own"
mkdir -p "$WORK_IP/a" "$WORK_IP/b" "$WORK_IP/c"
printf '#!/bin/bash\ncase "$*" in *"addr show"*) echo "2: ens160    inet 192.168.122.50/24 brd x scope global ens160" ;; *"route get"*) echo "1.1.1.1 via 192.168.122.2 dev ens160 src 192.168.122.50 uid 1000" ;; esac\n' > "$WORK_IP/a/ip"
printf '#!/bin/bash\ncase "$*" in *"addr show"*) printf "2: ens160    inet 192.168.122.50/24 x\\n2: ens160    inet 172.25.250.10/24 x\\n" ;; *"route get"*) echo "1.1.1.1 dev ens160 src 192.168.122.50" ;; esac\n' > "$WORK_IP/b/ip"
printf '#!/bin/bash\nexit 1\n' > "$WORK_IP/c/ip"
chmod +x "$WORK_IP"/*/ip
addrs() { PATH="$WORK_IP/$1:$PATH" LAB_MODE=single "${@:2}" bash -c 'set -euo pipefail; . "$OSLAB_ROOT/lib/env.sh"; echo "$WORKSTATION_IP $SERVERA_IP $SERVERB_IP $LAB_SUBNET"'; }
check "all three names use the VM's own address" '[ "$(addrs a)" = "192.168.122.50 192.168.122.50 192.168.122.50 192.168.122" ]'
check "a VM set up earlier keeps 172.25.250.10" '[ "$(addrs b)" = "172.25.250.10 172.25.250.10 172.25.250.10 172.25.250" ]'
check "no address found: the usual one, without stopping" '[ "$(addrs c)" = "172.25.250.10 172.25.250.10 172.25.250.10 172.25.250" ]'
check "SERVERA_IP set by hand wins" '[ "$(addrs a env SERVERA_IP=10.1.2.3)" = "10.1.2.3 10.1.2.3 10.1.2.3 10.1.2" ]'
check "the three-VM lab is unchanged" '[ "$(PATH="$WORK_IP/a:$PATH" LAB_MODE=three bash -c ". \"\$OSLAB_ROOT/lib/env.sh\"; echo \$WORKSTATION_IP \$SERVERA_IP \$SERVERB_IP")" = "172.25.250.9 172.25.250.10 172.25.250.11" ]'

echo "=== reaching a VM by another address"
out="$(OSLAB_SERVERA_ADDR=192.168.1.50 bash -c '. "$OSLAB_ROOT/lib/common.sh"; . "$OSLAB_ROOT/lib/doctor.sh"; echo "$(tgt servera) $(tgt serverb)"')"
check "address given, else the name" '[ "$out" = "192.168.1.50 serverb" ]'
out="$(bash -c '. "$OSLAB_ROOT/lib/common.sh"; . "$OSLAB_ROOT/lib/doctor.sh"; ask_address servera </dev/null; echo rc=$?')"
check "no terminal: no question" '[ "$out" = "rc=1" ]'

echo
[ "$failures" = 0 ] && echo "All doctor tests passed." || { echo "$failures doctor test(s) failed."; exit 1; }
