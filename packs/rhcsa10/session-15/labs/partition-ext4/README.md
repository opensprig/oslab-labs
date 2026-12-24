# Guided exercise: partition-ext4

## Outcomes
- Create a GPT partition table and a partition with `parted`.
- Create an ext4 file system with a label.
- Mount by label permanently with `/etc/fstab`.
- Check an unmounted ext4 file system with `e2fsck`.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start partition-ext4
[student@workstation ~]$ ssh servera
```
This lab uses the **second empty disk** of servera, normally `/dev/sdc` (the setting `LAB_DISK2` can change it). Setup erased it. If you did the storage labs before, run their `oslab finish` first.

## Instructions
1. **Create a GPT partition table and one partition of 400 MiB on /dev/sdc**
   Check the disk first with `lsblk`: `/dev/sdc` must have no partitions. Then use `parted` in script mode (`-s`) so it runs without questions: create a **GPT** label with `mklabel gpt`, then a partition with `mkpart`, a name (`data2`), the file system hint `ext4`, a start of `1MiB` and an end of `401MiB`.
   Use `sudo`. `lsblk /dev/sdc` should show `sdc1` of 400 MiB. If your lab disk has another name, use that.
   ```
   [student@servera ~]$ lsblk /dev/sdc
   [student@servera ~]$ sudo parted -s /dev/sdc mklabel gpt mkpart data2 ext4 1MiB 401MiB
   [student@servera ~]$ sudo udevadm settle
   [student@servera ~]$ lsblk /dev/sdc
   ```
2. **Create an ext4 file system with the label DATA2 on the partition**
   A partition is empty until you put a file system on it. `mkfs.ext4 -L DATA2 /dev/sdc1` creates an **ext4** file system and gives it the label `DATA2`. A label is a name you choose, and it makes mounting easier to read than a device name.
   Check with `sudo blkid /dev/sdc1`: it shows `TYPE="ext4"` and `LABEL="DATA2"`.
   ```
   [student@servera ~]$ sudo mkfs.ext4 -L DATA2 /dev/sdc1
   [student@servera ~]$ sudo blkid /dev/sdc1
   ```
3. **Mount it on /data2 by label, permanently**
   Create the mount point `/data2`. Add a line to `/etc/fstab` that mounts the label: `LABEL=DATA2  /data2  ext4  defaults,nofail  0 2`. The six fields are device, mount point, file system type, options, dump flag and fsck order. `nofail` lets the system boot even if the disk is missing.
   Then run `sudo systemctl daemon-reload` and `sudo mount -a`, which mounts everything in fstab. A mistake here can stop the boot, so check with `findmnt /data2`.
   ```
   [student@servera ~]$ sudo mkdir /data2
   [student@servera ~]$ echo 'LABEL=DATA2  /data2  ext4  defaults,nofail  0 2' | sudo tee -a /etc/fstab
   [student@servera ~]$ sudo systemctl daemon-reload
   [student@servera ~]$ sudo mount -a
   [student@servera ~]$ findmnt /data2
   ```
4. **Save the usage of /data2 in ~/df.txt**
   `df -hT /data2` prints the file system type, size, used and free space for the file system that holds that path (`-h` is human-readable, `-T` adds the type). Save the output in `/home/student/df.txt` (also written `~/df.txt`).
   ```
   [student@servera ~]$ df -hT /data2 > ~/df.txt
   [student@servera ~]$ cat ~/df.txt
   ```
5. **Check the unmounted file system with e2fsck and save the result in ~/fsck.txt**
   A file system must be **unmounted** before you check it. Unmount `/data2`, run `sudo e2fsck -f /dev/sdc1` (`-f` forces a check even if it looks clean) and save the output in `/home/student/fsck.txt` (also written `~/fsck.txt`). Then mount it again with `sudo mount -a`.
   The last lines show the number of files, blocks and fragmentation.
   ```
   [student@servera ~]$ sudo umount /data2
   [student@servera ~]$ sudo e2fsck -f /dev/sdc1 | tee ~/fsck.txt
   [student@servera ~]$ sudo mount -a
   [student@servera ~]$ findmnt /data2
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade partition-ext4
[student@workstation ~]$ oslab finish partition-ext4
```
