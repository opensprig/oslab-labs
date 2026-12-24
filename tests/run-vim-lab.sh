#!/usr/bin/env bash
# Offline test of the vim-edit lab (ssh is replaced by tests/mockbin/ssh).
# The user and sudo labs need real VMs and cannot be tested this way.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"
export PATH="$HERE/mockbin:$ROOT/bin:$PATH"
export HOME
HOME="$(mktemp -d)"
trap 'rm -rf "$HOME"' EXIT

oslab start vim-edit >/dev/null
if oslab grade vim-edit >/dev/null 2>&1; then echo "grade passed BEFORE solving: test failure"; exit 1; fi
bash "$ROOT/packs/rhcsa10/session-02/labs/vim-edit/solution.sh" >/dev/null
oslab grade vim-edit
oslab finish vim-edit >/dev/null
[ ! -e "$HOME/vimlab" ] || { echo "reset left files behind"; exit 1; }
echo "vim-edit: OK"
