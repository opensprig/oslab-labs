#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts node1 node2
# A project folder from an earlier try is kept aside, never deleted.
if [ -e ~/ansible ]; then
  aside=~/ansible.before-$(date +%Y%m%d-%H%M%S)
  mv ~/ansible "$aside"
  info "Your earlier ~/ansible is kept in $aside"
fi
touch ~/.oslab-rhce-inventory
info "Lab rhce-inventory is ready. Create the project in ~/ansible on control."
