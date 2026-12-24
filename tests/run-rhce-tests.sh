#!/usr/bin/env bash
# Offline tests of the RHCE lab pack (rhce10): the lab list, the first lab (rhce-inventory) from start to a passing
# grade, and the RHCE oslab doctor. ssh runs locally (tests/mockbin/ssh) and ansible is a small stand-in
# (tests/mockbin-ansible), so nothing outside a temporary "student home" is touched.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/home" "$WORK/names"
printf '#!/bin/sh\ncase "$2" in control|node1|node2) echo "172.25.250.2$(printf %%s "$2" | tr -dc 0-9 | sed s/^$/0/) $2"; exit 0 ;; esac\nexec /usr/bin/getent "$@"\n' > "$WORK/names/getent"; chmod +x "$WORK/names/getent"
export PATH="$WORK/names:$HERE/mockbin-ansible:$HERE/mockbin:$ROOT/bin:$PATH"
export HOME="$WORK/home" OSLAB_CONFIG_DIR="$WORK/config" OSLAB_STATE_DIR="$WORK/state" OSLAB_SEND_RESULTS=no OSLAB_PACK=rhce10
failures=0
check() { if eval "$2"; then echo "  ok   $1"; else echo "  FAIL $1"; failures=$((failures + 1)); fi; }

echo "=== the RHCE pack"
check "its settings name control, node1 and node2" 'oslab config >/dev/null && [ "$(bash -c ". $ROOT/lib/env.sh; echo \$LAB_HOSTS; lab_ip node2")" = "control node1 node2
172.25.250.22" ]'
check "RHCSA keeps its own machines" '[ "$(OSLAB_PACK=rhcsa10 bash -c ". $ROOT/lib/env.sh; echo \$LAB_HOSTS")" = "workstation servera serverb" ]'
check "oslab list shows the RHCE lab with its pack" 'oslab list | grep -E "^rhce-inventory +rhce10 +01 " >/dev/null'

echo "=== rhce-inventory, from start to a passing grade"
mkdir -p "$HOME/ansible" && echo keep > "$HOME/ansible/old.txt"
out="$(oslab start rhce-inventory 2>&1)"
check "start keeps an earlier ~/ansible aside" '[[ "$out" == *"is kept in"* ]] && ls -d "$HOME"/ansible.before-* >/dev/null && [ ! -e "$HOME/ansible" ]'
out="$(oslab grade rhce-inventory 2>&1 || true)"
check "grade fails before the work" '[[ "$out" == *"[ FAIL ] The project folder ~/ansible exists"* ]]'
( cd "$HOME" && bash "$ROOT/packs/rhce10/session-01/labs/rhce-inventory/solution.sh" >/dev/null )
out="$(oslab grade rhce-inventory 2>&1)" || { echo "$out"; failures=$((failures + 1)); }
check "grade passes after the solution" '[[ "$out" == *"10 of 10 checks passed"* ]]'
sed -i 's/^prod$/node2/' "$HOME/ansible/inventory"
out="$(oslab grade rhce-inventory 2>&1 || true)"
check "a wrong group of groups is caught" '[[ "$out" == *"[ FAIL ] Group webservers is made of the groups dev and prod"* ]]'
out="$(oslab finish rhce-inventory 2>&1)"
check "finish removes only the lab's project" '[ ! -e "$HOME/ansible" ] && ls -d "$HOME"/ansible.before-*/old.txt >/dev/null'

echo "=== oslab verify runs the RHCE lab end to end"
out="$(OSLAB_VERIFY_DIR="$WORK/verify" VERIFY_REMOTE_DIR="$WORK" oslab verify rhce-inventory --yes --no-send 2>&1)" || { echo "$out"; failures=$((failures + 1)); }
check "verify passes the lab (fails before, passes after, repeats)" 'grep -qE "^rhce-inventory +PASS" <<<"$out" && [[ "$out" == *"all 10 checks pass"* ]]'

echo "=== oslab doctor for RHCE"
out="$(OSLAB_DOCTOR_ANY_USER=yes oslab doctor --check 2>&1 || true)"
check "doctor runs the RHCE check" '[[ "$out" == *"Checking the OpenSprig RHCE lab (control, node1, node2)"* ]]'
check "it checks Ansible on control" '[[ "$out" == *"Ansible is installed on control (ansible [core 2.16.3])"* ]]'
check "it checks SSH and Python on each node" '[[ "$out" == *"SSH to node1 as "*"works without a password"* ]] && [[ "$out" == *"Python 3 is installed on node2"* ]]'
check "it checks Ansible reaches the nodes" '[[ "$out" == *"[ PASS ] Ansible reaches node1 and node2"* ]]'
out="$(OSLAB_DOCTOR_ANY_USER=yes oslab doctor </dev/null 2>&1 || true)"
check "with problems it says to fix them by hand (no RHCSA fixes)" '[[ "$out" != *"Fixing"* ]] && { [[ "$out" == *"Fix the lines marked FAIL by hand"* ]] || [[ "$out" == *"0 failed"* ]]; }'
out="$(LAB_MODE=single OSLAB_DOCTOR_ANY_USER=yes oslab doctor --check 2>&1 || true)"
check "the one-VM lab says control plays node1 and node2" '[[ "$out" == *"one VM: control plays node1 and node2"* ]]'

echo "=== lab pages"
check "every lab page follows the portal's rules, RHCE's too" 'python3 "$ROOT/tests/check-portal.py" >/dev/null'

if [ "$failures" -eq 0 ]; then echo "ALL RHCE TESTS PASSED"; else echo "$failures FAILURE(S)"; exit 1; fi
