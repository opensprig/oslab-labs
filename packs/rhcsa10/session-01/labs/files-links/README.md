# Guided exercise: files-links

## Outcomes
- Create hard links and symbolic links.
- Explain what happens to each link when the original file is changed, deleted or replaced.

**Run on:** `servera`.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start files-links
[student@workstation ~]$ ssh servera
[student@servera ~]$ cat ~/docs/report.txt
Quarterly report v1
```

## Instructions
1. Create the backup directory.
   ```
   [student@servera ~]$ mkdir ~/backup
   ```
2. Create a **hard link** (`ln` without options).
   ```
   [student@servera ~]$ ln ~/docs/report.txt ~/backup/report.hard
   ```
3. Create a **symbolic link** with `-s`. Use the absolute path as the target.
   ```
   [student@servera ~]$ ln -s /home/student/docs/report.txt ~/backup/report.sym
   ```
4. Append a line through the hard link, then read the original and the symbolic link.
   ```
   [student@servera ~]$ echo Reviewed >> ~/backup/report.hard
   [student@servera ~]$ cat ~/docs/report.txt ~/backup/report.sym
   Quarterly report v1
   Reviewed
   Quarterly report v1
   Reviewed
   ```
   Every name shows the change: the hard link is the same file, and the symbolic link points to it.
5. Compare inode numbers and link counts.
   ```
   [student@servera ~]$ ls -li ~/docs/report.txt ~/backup/
   1138855 -rw-r--r--. 2 student student 29 Dec  1 12:03 /home/student/docs/report.txt
   /home/student/backup/:
   1138855 -rw-r--r--. 2 student student 29 Dec  1 12:03 report.hard
   1138858 lrwxrwxrwx. 1 student student 28 Dec  1 12:03 report.sym -> /home/student/docs/report.txt
   ```
   Read it like this:
   - `report.txt` and `report.hard` have the **same inode number** and a **link count of 2**: two names, one file.
   - `report.sym` has its **own inode**, starts with `l`, and shows `->` to its target.
   (Your inode numbers will differ.)
6. Delete the original and try both links.
   ```
   [student@servera ~]$ rm ~/docs/report.txt
   [student@servera ~]$ cat ~/backup/report.hard
   Quarterly report v1
   Reviewed
   [student@servera ~]$ cat ~/backup/report.sym
   cat: /home/student/backup/report.sym: No such file or directory
   ```
   The data survives through the hard link. The symbolic link is now **dangling**: it stores a path and that path is gone.
7. Create a new original and read both links again.
   ```
   [student@servera ~]$ echo "Quarterly report v2" > ~/docs/report.txt
   [student@servera ~]$ cat ~/backup/report.sym
   Quarterly report v2
   [student@servera ~]$ cat ~/backup/report.hard
   Quarterly report v1
   Reviewed
   ```
   The symbolic link follows the **path**, so it shows the new file. The hard link still holds the **old data** (the old inode).

## Check your work
On workstation run `oslab grade files-links` (or press **Check** on the lab page) after step 7. Each check names the
step it proves. What you should have seen on the way:

| Question | How to check | Expected |
|---|---|---|
| Are the hard link and original the same file? | `ls -li` before step 6 | same inode, link count 2 |
| Is `report.sym` a symbolic link? | `ls -l ~/backup/report.sym` | starts with `l`, shows `->` target |
| Which link survives deleting the original? | step 6 | only the hard link |
| Where does the symbolic link point? | `readlink -f ~/backup/report.sym` | `/home/student/docs/report.txt` |

## Finish
`oslab finish files-links` (on workstation).
