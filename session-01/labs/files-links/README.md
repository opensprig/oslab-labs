# Guided exercise: files-links

**Goal:** see how hard links and symbolic links behave when the original file changes or disappears.

**Run on:** `servera`.

## Prepare
On workstation: `oslab start files-links`
This creates `~/docs/report.txt` containing `Quarterly report v1`.

## Tasks
1. Create the directory `~/backup`.
2. Create a hard link `~/backup/report.hard` that points to `~/docs/report.txt`.
3. Create a symbolic link `~/backup/report.sym` that points to the absolute path `/home/student/docs/report.txt`.
4. Append the line `Reviewed` to `~/backup/report.hard`. Read `~/docs/report.txt` and `~/backup/report.sym`. What do you see, and why?
5. Use `ls -li` to compare inode numbers and link counts of the three names.
6. Delete `~/docs/report.txt`. Try to read both links. Which one still works?
7. Create a new `~/docs/report.txt` containing `Quarterly report v2`. Read both links again.

## Check and clean up
Ask yourself: why did the hard link keep the old data, and why did the symbolic link follow the new file?
Compare with `solution.sh` if you get stuck. When you are done: `oslab finish files-links`
