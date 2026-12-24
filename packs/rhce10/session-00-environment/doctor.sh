#!/usr/bin/env bash
# RHCE lab pack: oslab doctor's check. Run it through `oslab doctor` on control as the lab user. It only checks:
# nothing is changed. The PASS and FAIL lines go to the learning portal (Lab ready on the Lab setup page).
set -uo pipefail
export OSLAB_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)" OSLAB_PACK=rhce10
# shellcheck disable=SC1091
. "$OSLAB_ROOT/lib/env.sh"

pass=0
fail=0
record() { if [ -n "${OSLAB_RESULTS:-}" ]; then printf '%s\t%s\t\n' "$1" "$2" >> "$OSLAB_RESULTS" 2>/dev/null || true; fi; }
ok()   { printf '  [ PASS ] %s\n' "$1"; pass=$((pass + 1)); record PASS "$1"; }
bad()  { printf '  [ FAIL ] %s\n' "$1"; fail=$((fail + 1)); record FAIL "$1"; }
note() { printf '  [ INFO ] %s\n' "$1"; }
ssh_opts=(-o BatchMode=yes -o "ConnectTimeout=${SSH_TIMEOUT:-5}")
remote() { local h="$1"; shift; ssh "${ssh_opts[@]}" "${LAB_USER}@$h" "$@"; }
nodes="node1 node2"

if [ "${LAB_MODE:-three}" = single ]; then echo "Checking the OpenSprig RHCE lab (one VM: control plays node1 and node2)"
else echo "Checking the OpenSprig RHCE lab (control, node1, node2)"; fi

# control
if [ "$(id -un)" = "${LAB_USER}" ] || [ "${OSLAB_DOCTOR_ANY_USER:-no}" = yes ]; then ok "You are ${LAB_USER} on control"
else bad "Run oslab doctor as ${LAB_USER} on control, not as $(id -un)"; fi
id="$( . /etc/os-release 2>/dev/null; echo "${ID:-} ${VERSION_ID:-}")"
if os_ok "${id%% *}" "${id#* }"; then ok "control runs a supported OS (${id})"; else bad "control runs ${id:-an unknown OS}. The RHCE labs need RHEL ${SUPPORTED_RHEL}"; fi
if command -v ansible >/dev/null 2>&1 && command -v ansible-playbook >/dev/null 2>&1; then ok "Ansible is installed on control ($(ansible --version 2>/dev/null | head -n1))"
else bad "Ansible is not installed on control. Run: sudo dnf install -y ansible-core"; fi
if sudo -n true 2>/dev/null; then ok "${LAB_USER} can use sudo without a password on control"
else bad "${LAB_USER} needs sudo without a password on control (see the Lab setup page)"; fi

# managed nodes
for h in $nodes; do
  if getent hosts "$h" >/dev/null 2>&1; then ok "The name $h resolves ($(getent hosts "$h" | awk '{print $1; exit}'))"
  else bad "The name $h does not resolve. Add it to /etc/hosts on control (see the Lab setup page)"; continue; fi
  if remote "$h" true >/dev/null 2>&1; then ok "SSH to $h as ${LAB_USER} works without a password"
  else bad "SSH to $h as ${LAB_USER} needs a password or fails. Run: ssh-copy-id ${LAB_USER}@$h"; continue; fi
  if remote "$h" 'sudo -n true' >/dev/null 2>&1; then ok "${LAB_USER} can use sudo without a password on $h"
  else bad "${LAB_USER} needs sudo without a password on $h (Ansible's become uses it)"; fi
  if remote "$h" 'command -v python3' >/dev/null 2>&1; then ok "Python 3 is installed on $h (Ansible needs it)"
  else bad "Python 3 is missing on $h. Run on $h: sudo dnf install -y python3"; fi
  [ "$(remote "$h" getenforce 2>/dev/null)" = Enforcing ] || note "SELinux is not enforcing on $h (the course expects enforcing)"
done

# Ansible end to end
if command -v ansible >/dev/null 2>&1; then
  if ANSIBLE_HOST_KEY_CHECKING=False ansible all -i "node1,node2," -u "${LAB_USER}" -m ansible.builtin.ping >/dev/null 2>&1; then
    ok "Ansible reaches node1 and node2 (ansible all -m ping)"
  else
    bad "Ansible cannot reach node1 and node2. Fix the SSH lines above, then try: ansible all -i node1,node2, -m ping"
  fi
fi

echo
echo "  ${pass} passed, ${fail} failed"
[ "$fail" -eq 0 ]
