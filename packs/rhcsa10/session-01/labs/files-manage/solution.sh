#!/usr/bin/env bash
# Walkthrough for files-manage. Run on servera as student.
set -euo pipefail
cd ~

mkdir -p media/music media/pictures media/videos media/archive   # 1
touch media/music/track{01..04}.mp3                               # 2
touch media/pictures/img{01..03}.png
cp media/pictures/img01.png media/archive/                        # 3
mv media/music/track04.mp3 media/archive/                         # 4
cp -r media/music media/archive/music-backup                      # 5 (-r copies directories)
mv media/pictures/img03.png media/pictures/cover.png              # 6 (mv also renames)
rm ~/obsolete-notes.txt                                           # 7
ls -R media
