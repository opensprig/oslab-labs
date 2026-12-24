#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

# Graded on control, where the student works (nothing runs over SSH except Ansible's own connections).
info "Grading rhce-inventory on control"
here() { bash -c "$1"; }
cfg=~/ansible/ansible.cfg
# key = value lines of ansible.cfg, any spacing and case of the value.
cfg_is() { grep -Eiq "^[[:space:]]*$1[[:space:]]*=[[:space:]]*($2)[[:space:]]*(#.*)?\$" "$cfg" 2>/dev/null; }

task dir
check "The project folder ~/ansible exists" test -d ~/ansible

task cfg
check "ansible.cfg uses ./inventory" cfg_is inventory '(\./)?inventory'
check "ansible.cfg connects as student" cfg_is remote_user student
check "ansible.cfg turns on become with sudo" here "grep -Eiq '^[[:space:]]*become[[:space:]]*=[[:space:]]*(true|yes)' '$cfg' && { ! grep -Eiq '^[[:space:]]*become_method[[:space:]]*=' '$cfg' || grep -Eiq '^[[:space:]]*become_method[[:space:]]*=[[:space:]]*sudo[[:space:]]*\$' '$cfg'; }"
check "ansible.cfg does not ask for the become password" here "test -f '$cfg' && ! grep -Eiq '^[[:space:]]*become_ask_pass[[:space:]]*=[[:space:]]*(true|yes)' '$cfg'"

# The inventory as Ansible reads it (any format: INI or YAML).
groups_json="$(cd ~/ansible 2>/dev/null && ansible-inventory --list 2>/dev/null || echo '{}')"
group_has() { printf '%s' "$groups_json" | python3 -c '
import json, sys
inv = json.load(sys.stdin); group, want = sys.argv[1], set(sys.argv[2:])
def hosts(g, seen=()):
    if g in seen or g not in inv: return set()
    out = set(inv[g].get("hosts", []))
    for c in inv[g].get("children", []): out |= hosts(c, seen + (g,))
    return out
sys.exit(0 if hosts(group) == want else 1)' "$@"; }
children_are() { printf '%s' "$groups_json" | python3 -c '
import json, sys
inv = json.load(sys.stdin); g = sys.argv[1]
sys.exit(0 if set(inv.get(g, {}).get("children", [])) == set(sys.argv[2:]) else 1)' "$@"; }

task inventory
check "Group dev is node1" group_has dev node1
check "Group prod is node2" group_has prod node2
check "Group webservers is made of the groups dev and prod" children_are webservers dev prod

task ping
check "ansible all -m ping reaches node1 and node2" here 'cd ~/ansible && [ "$(ansible all -m ansible.builtin.ping -o 2>/dev/null | grep -c SUCCESS)" = 2 ]'
check "ansible webservers --list-hosts lists node1 and node2" here 'cd ~/ansible && h="$(ansible webservers --list-hosts 2>/dev/null)" && grep -qw node1 <<<"$h" && grep -qw node2 <<<"$h"'

summary
