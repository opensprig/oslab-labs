#!/usr/bin/env bash
# Run on workstation as student. Checks that the lab environment is ready for Session 1.
set -uo pipefail

pass=0
fail=0
ok()  { printf '  [ PASS ] %s\n' "$1"; pass=$((pass + 1)); }
bad() { printf '  [ FAIL ] %s\n' "$1"; fail=$((fail + 1)); }
chk() { local d="$1"; shift; if "$@" >/dev/null 2>&1; then ok "$d"; else bad "$d"; fi; }

ssh_opts=(-o BatchMode=yes -o ConnectTimeout=5)

echo "Checking the OpenSprig RHCSA lab"
chk "This machine is workstation.lab.example.com" test "$(hostname -f)" = workstation.lab.example.com
chk "oslab command is installed" command -v oslab
chk "RHEL 10 is installed on workstation" grep -q 'VERSION_ID="10' /etc/os-release
chk "SELinux is enforcing on workstation" test "$(getenforce)" = Enforcing

for h in servera serverb; do
  chk "$h resolves" getent hosts "$h"
  chk "$h answers ping" ping -c1 -W2 "$h"
  chk "SSH to $h works without a password" ssh "${ssh_opts[@]}" "student@$h" true
  chk "student has sudo on $h" ssh "${ssh_opts[@]}" "student@$h" 'sudo -n true'
  chk "$h runs RHEL 10" ssh "${ssh_opts[@]}" "student@$h" "grep -q 'VERSION_ID=\"10' /etc/os-release"
  chk "SELinux is enforcing on $h" ssh "${ssh_opts[@]}" "student@$h" 'test "$(getenforce)" = Enforcing'
  chk "$h has internet access" ssh "${ssh_opts[@]}" "student@$h" 'curl -s -m 8 -o /dev/null https://access.redhat.com'
done

echo
if [ "$fail" -eq 0 ]; then
  echo "All $pass checks passed. Your lab is ready. Take a snapshot of each VM named clean-install."
  exit 0
fi
echo "$fail of $((pass + fail)) checks failed. Fix them before Session 1."
exit 1
