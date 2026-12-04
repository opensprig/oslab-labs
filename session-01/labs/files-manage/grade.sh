#!/usr/bin/env bash
set -euo pipefail
. "${OSLAB_ROOT:?run this through oslab}/lib/common.sh"

need_hosts servera
info "Checking files-manage"

task dirs
check_on 'media has music, pictures, videos and archive' servera 'cd ~/media && test -d music && test -d pictures && test -d videos && test -d archive'
task files
check_on 'The tracks and the images were created' servera 'cd ~/media && test -f music/track01.mp3 && test -f music/track02.mp3 && test -f music/track03.mp3 && test -f pictures/img01.png && test -f pictures/img02.png'
task copy-img
check_on 'img01.png was copied to archive and is still in pictures' servera 'test -f ~/media/archive/img01.png && test -f ~/media/pictures/img01.png'
task move-track
check_on 'track04.mp3 was moved to archive' servera 'test -f ~/media/archive/track04.mp3 && test ! -e ~/media/music/track04.mp3'
task copy-dir
check_on 'music was copied to archive/music-backup' servera 'test -f ~/media/archive/music-backup/track01.mp3 && test -d ~/media/music'
task rename
check_on 'img03.png was renamed to cover.png' servera 'test -f ~/media/pictures/cover.png && test ! -e ~/media/pictures/img03.png'
task delete
check_on 'obsolete-notes.txt was deleted' servera 'test ! -e ~/obsolete-notes.txt'

summary
