#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera
on servera 'rm -rf ~/vimlab'
info "Lab vim-edit cleaned up."
