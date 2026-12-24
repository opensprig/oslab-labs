#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

# Only a project folder this lab started is removed; anything else stays.
if [ -f ~/.oslab-rhce-inventory ]; then
  rm -rf ~/ansible ~/.oslab-rhce-inventory
  info "Lab rhce-inventory is cleaned up (~/ansible removed)."
else
  info "Nothing to clean up: this lab was not started here."
fi
