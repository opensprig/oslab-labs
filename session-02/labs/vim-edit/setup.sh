#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera
on servera 'rm -rf ~/vimlab && mkdir ~/vimlab && printf "%s\n" "# application settings" "name=demo" "port=8080" "mode=testing" "debug=true" "owner=nobody" "title=demo portal" > ~/vimlab/app.conf'
info "Lab vim-edit is ready. Log in with: ssh ${LAB_USER}@servera"
