#!/usr/bin/env bash
# Offline tests of the doctor helpers: the /etc/hosts plan it shows, and reaching a VM by another address.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"
export OSLAB_ROOT="$ROOT" HOME="$(mktemp -d)"
trap 'rm -rf "$HOME"' EXIT
failures=0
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
out="$(LAB_MODE=single bash -c '. "$OSLAB_ROOT/lib/common.sh"; . "$OSLAB_ROOT/lib/doctor.sh"; hosts_plan')"
check "all three names on servera's address" '[ "$(printf "%s\n" "$out" | grep -c "172.25.250.10")" = 3 ]'

echo "=== reaching a VM by another address"
out="$(OSLAB_SERVERA_ADDR=192.168.1.50 bash -c '. "$OSLAB_ROOT/lib/common.sh"; . "$OSLAB_ROOT/lib/doctor.sh"; echo "$(tgt servera) $(tgt serverb)"')"
check "address given, else the name" '[ "$out" = "192.168.1.50 serverb" ]'
out="$(bash -c '. "$OSLAB_ROOT/lib/common.sh"; . "$OSLAB_ROOT/lib/doctor.sh"; ask_address servera </dev/null; echo rc=$?')"
check "no terminal: no question" '[ "$out" = "rc=1" ]'

echo
[ "$failures" = 0 ] && echo "All doctor tests passed." || { echo "$failures doctor test(s) failed."; exit 1; }
