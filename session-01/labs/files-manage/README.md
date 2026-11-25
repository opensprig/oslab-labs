# Guided exercise: files-manage

**Goal:** build a small media workspace and practise `mkdir`, `touch`, `cp`, `mv` and `rm`.

**Run on:** `servera` (log in from workstation with `ssh student@servera`).

## Prepare
On workstation: `oslab start files-manage`

## Tasks
Work in the student home directory on servera.

1. Create a directory `media` with four subdirectories: `music`, `pictures`, `videos` and `archive`.
2. Create these empty files with `touch` (brace expansion saves typing):
   - `media/music/track01.mp3` to `track04.mp3`
   - `media/pictures/img01.png` to `img03.png`
3. Copy `media/pictures/img01.png` into `media/archive`.
4. Move `media/music/track04.mp3` into `media/archive`.
5. Copy the whole `media/music` directory into `media/archive/music-backup`. Think about which `cp` option you need for directories.
6. Rename `media/pictures/img03.png` to `media/pictures/cover.png`.
7. Delete the file `~/obsolete-notes.txt`.

Use `ls -R media` to look at your result.

## Check and clean up
There is no grade for a guided exercise. Compare with `solution.sh` if you get stuck.
When you are done: `oslab finish files-manage`
