# Guided exercise: swap-file

## Outcomes
- Create a file of a fixed size with `dd`.
- Format it with `mkswap` and activate it with `swapon`.
- Set a swap priority.
- Make swap permanent in `/etc/fstab`.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start swap-file
[student@workstation ~]$ ssh servera
```
Setup removed any earlier `/swapfile` from this lab. Swap on a file is useful when you cannot change the partitions.

## Instructions
1. **Create the file /swapfile of 256 MiB**
   Swap space needs a file with real disk blocks. `dd` copies bytes from one place to another: `dd if=/dev/zero of=/swapfile bs=1M count=256` writes 256 blocks of 1 MiB filled with zeros. (`fallocate` is faster, but on some file systems the blocks are not fully allocated, so `dd` is the safe choice.)
   Use `sudo`. Check the size with `ls -lh /swapfile`.
   ```
   [student@servera ~]$ sudo dd if=/dev/zero of=/swapfile bs=1M count=256 status=progress
   [student@servera ~]$ ls -lh /swapfile
   ```
2. **Set the permissions of /swapfile to 600 and make it swap**
   Swap can hold passwords and other secrets from memory, so only root may read it. Set the mode to `600`. Then write the swap signature with `mkswap /swapfile`. Systems refuse to use a swap file that other users can read.
   ```
   [student@servera ~]$ sudo chmod 600 /swapfile
   [student@servera ~]$ sudo mkswap /swapfile
   ```
3. **Activate /swapfile with priority 10**
   `swapon /swapfile` activates it. When there are several swap areas, the one with the **higher priority number** is used first; the option `-p 10` sets it. Check with `swapon --show` and `free -m`.
   ```
   [student@servera ~]$ sudo swapon -p 10 /swapfile
   [student@servera ~]$ swapon --show
   ```
4. **Make it permanent in /etc/fstab**
   A swap area activated by hand is gone after a reboot. Add this line to `/etc/fstab`, with the same priority:
   `/swapfile  none  swap  defaults,pri=10  0 0`
   There is no mount point (`none`), and the type is `swap`. Run `sudo systemctl daemon-reload` afterwards.
   ```
   [student@servera ~]$ echo '/swapfile  none  swap  defaults,pri=10  0 0' | sudo tee -a /etc/fstab
   [student@servera ~]$ sudo systemctl daemon-reload
   ```
5. **Save the swap status in ~/swap.txt**
   Save the output of `swapon --show` followed by `free -m` in `/home/student/swap.txt` (also written `~/swap.txt`). The first shows each swap area with its size and use, and the second shows the totals.
   ```
   [student@servera ~]$ (swapon --show; free -m) > ~/swap.txt
   [student@servera ~]$ cat ~/swap.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade swap-file
[student@workstation ~]$ oslab finish swap-file
```
