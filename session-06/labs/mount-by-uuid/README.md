# Guided exercise: mount-by-uuid

## Outcomes
- Read the UUID of a file system with `blkid`.
- Mount a file system by UUID.
- Find the processes that keep a file system busy.
- Stop them and unmount the file system.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start mount-by-uuid
[student@workstation ~]$ ssh servera
```
Setup created two disk images: `/var/lib/lab-data.img` (an ext4 file system labelled `LABDATA`) and `/var/lib/lab-old.img`. The second one is already mounted on `/mnt/oldusb`, and a background process is using it.

## Instructions
1. **Attach /var/lib/lab-data.img as a loop device**
   Attach the disk image `/var/lib/lab-data.img` to a free loop device with `losetup`, so the system can see the file system inside it as a block device. Let `losetup` choose the device and print its name. Use `sudo`.
   ```
   [student@servera ~]$ sudo losetup --find --show /var/lib/lab-data.img
   ```
2. **Save the UUID of the LABDATA file system in ~/data-uuid.txt**
   Every file system has a unique ID called a **UUID**. Mounting by UUID is safer than by device name, because a name such as `/dev/loop1` can change between boots.
   Find the UUID of the file system with the label `LABDATA` (`sudo blkid` or `lsblk -f`) and save **only the UUID** in `/home/student/data-uuid.txt` (also written `~/data-uuid.txt`).
   ```
   [student@servera ~]$ sudo blkid -s UUID -o value $(sudo blkid -L LABDATA) > ~/data-uuid.txt
   [student@servera ~]$ cat ~/data-uuid.txt
   ```
3. **Mount the file system by UUID on /mnt/labdata**
   Create the mount point `/mnt/labdata` and mount the file system using the UUID you saved: `mount UUID=... /mnt/labdata` (you can use the contents of the file).
   Check with `findmnt /mnt/labdata`: the file system type should be `ext4`.
   ```
   [student@servera ~]$ sudo mkdir /mnt/labdata
   [student@servera ~]$ sudo mount UUID=$(cat ~/data-uuid.txt) /mnt/labdata
   [student@servera ~]$ findmnt /mnt/labdata
   ```
4. **Create /mnt/labdata/notes.txt with the text mounted by uuid**
   Write the line `mounted by uuid` into the file `/mnt/labdata/notes.txt`. The mount belongs to root, so use `sudo` (for example `echo ... | sudo tee /mnt/labdata/notes.txt`).
   ```
   [student@servera ~]$ echo 'mounted by uuid' | sudo tee /mnt/labdata/notes.txt
   [student@servera ~]$ cat /mnt/labdata/notes.txt
   ```
5. **Find which process keeps /mnt/oldusb busy and save its PID in ~/busy.txt**
   Try `sudo umount /mnt/oldusb`. It fails with `target is busy`, because a process has its working directory on that file system.
   Find the process with `sudo fuser -vm /mnt/oldusb` or `sudo lsof /mnt/oldusb`. It is a `sleep` command. Save its **PID** (just the number) in `/home/student/busy.txt` (also written `~/busy.txt`).
   ```
   [student@servera ~]$ sudo umount /mnt/oldusb
   [student@servera ~]$ sudo fuser -vm /mnt/oldusb
   [student@servera ~]$ pgrep -f 'sleep 100000' > ~/busy.txt
   [student@servera ~]$ cat ~/busy.txt
   ```
6. **Stop that process and unmount /mnt/oldusb**
   Stop the process by its PID with `kill` (use `sudo`), then run `sudo umount /mnt/oldusb`. Leave `/mnt/labdata` mounted.
   A file system can only be unmounted when no process uses it, which is why you stop the process first.
   ```
   [student@servera ~]$ sudo kill $(cat ~/busy.txt)
   [student@servera ~]$ sudo umount /mnt/oldusb
   [student@servera ~]$ findmnt /mnt/oldusb ; findmnt /mnt/labdata
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade mount-by-uuid
[student@workstation ~]$ oslab finish mount-by-uuid
```
