#!/usr/bin/env bash
# Run on workstation as the lab user (on servera in the one-VM lab). Checks that the lab environment is ready.
# Settings (RHEL versions, domain, user ...) come from lab.env. Run `oslab config` to see them.
#   SUPPORTED_RHEL="9 10" ./verify-env.sh      # accept only RHEL 9 and 10, this run only
#   SUPPORTED_RHEL=any   ./verify-env.sh       # do not check the OS version
set -uo pipefail

export OSLAB_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)"
# shellcheck disable=SC1091
. "$OSLAB_ROOT/lib/env.sh"

pass=0
fail=0
# `oslab doctor` sets OSLAB_RESULTS and sends these lines to the learning portal (your dashboard shows Lab ready).
record() { if [ -n "${OSLAB_RESULTS:-}" ]; then printf '%s\t%s\t\n' "$1" "$2" >> "$OSLAB_RESULTS" 2>/dev/null || true; fi; }
ok()  { printf '  [ PASS ] %s\n' "$1"; pass=$((pass + 1)); record PASS "$1"; }
# Not counted: things the course needs later, or that `oslab doctor` keeps right (shown, never sent as a failure).
note() { printf '  [ INFO ] %s\n' "$1"; }
bad() { printf '  [ FAIL ] %s\n' "$1"; fail=$((fail + 1)); record FAIL "$1"; }
chk() { local d="$1"; shift; if "$@" >/dev/null 2>&1; then ok "$d"; else bad "$d"; fi; }

ssh_opts=(-o BatchMode=yes -o "ConnectTimeout=${SSH_TIMEOUT}")
remote() { local h="$1"; shift; ssh "${ssh_opts[@]}" "${LAB_USER}@$h" "$@"; }

# Report the OS found and check it against SUPPORTED_RHEL / LAB_OS_IDS.
check_os() {  # check_os LABEL "ID VERSION_ID"
  local label="$1" id="${2%% *}" ver="${2#* }" name
  name="${id:-unknown} ${ver:-?}"
  if [ -n "$id" ] && os_ok "$id" "$ver"; then ok "$label runs a supported OS ($name)"
  else bad "$label runs $name. Allowed: ${SUPPORTED_RHEL} (IDs: ${LAB_OS_IDS}). Change SUPPORTED_RHEL in lab.env to allow it"; fi
}
os_of_local()  { ( . /etc/os-release; echo "${ID:-} ${VERSION_ID:-}" ); }
os_of_remote() { remote "$1" '. /etc/os-release; echo "${ID:-} ${VERSION_ID:-}"' 2>/dev/null; }

# points_here NAME : the name resolves to an address of this machine (one-VM lab).
points_here() {
  local a
  a="$(getent hosts "$1" | awk '{print $1; exit}')"
  [ -n "$a" ] && ip -o addr show | awk '{print $4}' | cut -d/ -f1 | grep -qxF "$a"
}
has_python() { command -v python3 || [ -x /usr/libexec/platform-python ]; }
has_addr() { ip -o addr show | awk '{print $4}' | cut -d/ -f1 | grep -qxF "$1"; }

# later_notes HOST... : INFO lines for what the course needs later (registration from session 5, extra disks from
# session 15) and for time sync. "local" is this VM.
later_notes() {
  local h
  for h in "$@"; do
    if [ "$h" = local ]; then
      run() { bash -c "$1"; }
      h="$(hostname -s 2>/dev/null || echo this VM)"
    else
      remote "$h" true >/dev/null 2>&1 || continue   # not reachable: the checks above already say so
      run() { remote "$h" "$1"; }
    fi
    run 'test -s /etc/pki/consumer/cert.pem' >/dev/null 2>&1 ||
      note "$h is not registered with Red Hat yet: the session 1 lab register-system does it (needed from session 5)"
    run 'systemctl is-active chronyd' >/dev/null 2>&1 ||
      note "chronyd is not running on $h, so its clock may drift: oslab doctor --fix starts it"
    case "$h" in servera*)
      run "lsblk -dn $LAB_DISK1" >/dev/null 2>&1 ||
        note "$h has no extra disk $LAB_DISK1 yet: add a 1 GB disk before session 15 and a second before session 16" ;;
    esac
  done
}

if [ "${LAB_MODE:-three}" = single ]; then
  echo "Checking the OpenSprig RHCSA lab (one VM)"
  chk "This machine is servera.${LAB_DOMAIN}" test "$(hostname -f)" = "servera.${LAB_DOMAIN}"
  chk "oslab command is installed" command -v oslab
  chk "You are logged in as ${LAB_USER}" test "$(id -un)" = "$LAB_USER"
  chk "${LAB_USER} has sudo without a password" sudo -n true
  check_os "servera" "$(os_of_local)"
  if [ "$REQUIRE_SELINUX_ENFORCING" = yes ]; then
    chk "SELinux is enforcing" test "$(getenforce)" = Enforcing
  fi
  chk "The lab uses this VM's address ${SERVERA_IP:-(none found)}" has_addr "${SERVERA_IP:-none}"
  for h in workstation servera serverb; do
    chk "The name $h points to this VM" points_here "$h"
  done
  chk "Python 3 is installed (oslab login and connect use it)" has_python
  chk "This VM has internet access" curl -s -m 8 -o /dev/null "${INTERNET_TEST_URL}"
  later_notes local
  echo
  if [ "$fail" -eq 0 ]; then
    echo "All $pass checks passed. Your lab is ready. Take a snapshot of the VM named clean-install."
    exit 0
  fi
  echo "$fail of $((pass + fail)) checks failed. 'oslab doctor' offers to fix most of them; fix the rest before Session 1."
  exit 1
fi

echo "Checking the OpenSprig RHCSA lab"
chk "This machine is workstation.${LAB_DOMAIN}" test "$(hostname -f)" = "workstation.${LAB_DOMAIN}"
chk "oslab command is installed" command -v oslab
check_os "workstation" "$(os_of_local)"
if [ "$REQUIRE_SELINUX_ENFORCING" = yes ]; then
  chk "SELinux is enforcing on workstation" test "$(getenforce)" = Enforcing
fi

for h in servera serverb; do
  chk "$h resolves" getent hosts "$h"
  chk "$h answers ping" ping -c1 -W2 "$h"
  chk "SSH to $h works without a password" remote "$h" true
  chk "${LAB_USER} has sudo on $h" remote "$h" 'sudo -n true'
  check_os "$h" "$(os_of_remote "$h")"
  if [ "$REQUIRE_SELINUX_ENFORCING" = yes ]; then
    chk "SELinux is enforcing on $h" remote "$h" 'test "$(getenforce)" = Enforcing'
  fi
  chk "$h has internet access" remote "$h" "curl -s -m 8 -o /dev/null ${INTERNET_TEST_URL}"
done
later_notes local servera serverb

echo
if [ "$fail" -eq 0 ]; then
  echo "All $pass checks passed. Your lab is ready. Take a snapshot of each VM named clean-install."
  exit 0
fi
echo "$fail of $((pass + fail)) checks failed. 'oslab doctor' offers to fix most of them; fix the rest before Session 1."
exit 1
