#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera serverb
for h in servera serverb; do
  if ! on "$h" "curl -s -m 8 -o /dev/null ${INTERNET_TEST_URL}"; then
    die "$h cannot reach ${INTERNET_TEST_URL}. Check the NAT network adapter."
  fi
done
info "Lab register-system is ready. Register all three VMs."
