#!/usr/bin/env bash
# Walkthrough for files-links. Run on servera as student.
set -euo pipefail
cd ~

mkdir ~/backup                                              # 1
ln ~/docs/report.txt ~/backup/report.hard                   # 2 hard link
ln -s "$HOME/docs/report.txt" ~/backup/report.sym        # 3 symbolic link (absolute path)
echo "Reviewed" >> ~/backup/report.hard                     # 4 same inode, so every name shows it
cat ~/docs/report.txt ~/backup/report.sym
ls -li ~/docs/report.txt ~/backup/                          # 5 same inode and link count 2 for hard link
rm ~/docs/report.txt                                        # 6 data survives through the hard link
cat ~/backup/report.hard
cat ~/backup/report.sym || echo "symlink is dangling"
echo "Quarterly report v2" > ~/docs/report.txt              # 7 new file, new inode
cat ~/backup/report.sym ~/backup/report.hard
