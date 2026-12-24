#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera
info "Checking vim-edit on servera"

check_on "app.conf exists" servera 'test -f ~/vimlab/app.conf'
task port
check_on "port is 9090" servera 'grep -qx "port=9090" ~/vimlab/app.conf'
task mode
check_on "mode is production" servera 'grep -qx "mode=production" ~/vimlab/app.conf'
task demo
check_on "every demo replaced by shop" servera 'grep -qx "name=shop" ~/vimlab/app.conf && grep -qx "title=shop portal" ~/vimlab/app.conf && ! grep -q demo ~/vimlab/app.conf'
task debug
check_on "debug line removed" servera '! grep -q "^debug=" ~/vimlab/app.conf'
task owner
check_on "owner is student" servera 'grep -qx "owner=student" ~/vimlab/app.conf'
task review save
check_on "last line is the review comment" servera '[ "$(tail -n 1 ~/vimlab/app.conf)" = "# reviewed by student" ]'
task todo
check_on "todo.txt has buy milk and call mom" servera 'grep -qx "buy milk" ~/vimlab/todo.txt && grep -qx "call mom" ~/vimlab/todo.txt'
task copyline
check_on "learn vim appears twice" servera '[ "$(grep -cx "learn vim" ~/vimlab/todo.txt)" -eq 2 ]'

summary
