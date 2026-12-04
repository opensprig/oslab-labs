#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera
info "Checking files-links"

task backup-dir
check_on '~/backup is a directory' servera 'test -d ~/backup'
task hard
check_on 'report.hard is a hard link (a regular file, not a symbolic link)' servera 'test -f ~/backup/report.hard && test ! -L ~/backup/report.hard'
task sym
check_on 'report.sym is a symbolic link to ~/docs/report.txt' servera 'test -L ~/backup/report.sym && test "$(readlink -m ~/backup/report.sym)" = "$(readlink -m ~/docs/report.txt)"'
task append
check_on 'Reviewed was added through the hard link' servera 'grep -qx "Quarterly report v1" ~/backup/report.hard && grep -qx Reviewed ~/backup/report.hard'
# After the original is deleted, the hard link is the only name left for the old data (link count 1).
task delete
check_on 'The hard link kept the old data when the original was deleted' servera 'test "$(stat -c %h ~/backup/report.hard)" = 1 && grep -qx "Quarterly report v1" ~/backup/report.hard'
task recreate
check_on 'The new report.txt holds version 2, and the symbolic link shows it' servera 'grep -qx "Quarterly report v2" ~/docs/report.txt && grep -qx "Quarterly report v2" ~/backup/report.sym'

summary
