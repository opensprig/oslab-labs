# Guided exercise: files-manage

## Outcomes
- Create directories and empty files, also many at once with brace expansion.
- Copy, move, rename and delete files and directories.

**Run on:** `servera`.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start files-manage
Lab files-manage is ready. Log in with: ssh student@servera
[student@workstation ~]$ ssh servera
[student@servera ~]$
```
All commands below run on servera in your home directory (`cd ~`).

## Instructions
1. Create the directory `media` with four subdirectories.
   ```
   [student@servera ~]$ mkdir -p media/music media/pictures media/videos media/archive
   ```
   `-p` creates missing parent directories, so `media` is made for you.

2. Create the empty files. Brace expansion saves typing.
   ```
   [student@servera ~]$ touch media/music/track{01..04}.mp3
   [student@servera ~]$ touch media/pictures/img{01..03}.png
   ```
   Preview what a brace expression produces with `echo media/music/track{01..04}.mp3`.

3. Copy `img01.png` into the archive.
   ```
   [student@servera ~]$ cp media/pictures/img01.png media/archive/
   ```

4. Move `track04.mp3` into the archive (the original disappears).
   ```
   [student@servera ~]$ mv media/music/track04.mp3 media/archive/
   ```

5. Copy the whole `music` directory. Directories need `-r`.
   ```
   [student@servera ~]$ cp -r media/music media/archive/music-backup
   ```
   Because step 4 already moved track04, the backup holds only track01 to track03.

6. Rename `img03.png` to `cover.png` (`mv` renames when source and destination are in the same directory).
   ```
   [student@servera ~]$ mv media/pictures/img03.png media/pictures/cover.png
   ```

7. Delete the temporary notes file.
   ```
   [student@servera ~]$ rm ~/obsolete-notes.txt
   ```

## Check your work
On workstation run `oslab grade files-manage` (or press **Check** on the lab page). Each check names the step it
proves. Your tree should look like this:
```
[student@servera ~]$ ls -R media
media:
archive  music  pictures  videos

media/archive:
img01.png  music-backup  track04.mp3

media/archive/music-backup:
track01.mp3  track02.mp3  track03.mp3

media/music:
track01.mp3  track02.mp3  track03.mp3

media/pictures:
cover.png  img01.png  img02.png

media/videos:
[student@servera ~]$ ls ~/obsolete-notes.txt
ls: cannot access '/home/student/obsolete-notes.txt': No such file or directory
```
If your listing differs, compare it with `solution.sh` and find which step is different.

| If you see | Likely cause |
|---|---|
| `cp: -r not specified; omitting directory` | Step 5 needs `cp -r`. |
| `music-backup` contains `music` inside it | `music-backup` already existed, so `cp -r` copied inside it. Remove it and repeat step 5. |
| `track04.mp3` is still in `media/music` | Step 4 was not run or used `cp` instead of `mv`. |

## Finish
`oslab finish files-manage` (on workstation).
