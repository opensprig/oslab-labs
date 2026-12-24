# Guided exercise: lvm-shrink-remove

## Outcomes
- Create a physical volume, a volume group and logical volumes.
- Shrink an ext4 logical volume with its file system using `lvreduce -r`.
- Rename a logical volume with `lvrename`.
- Review volumes with `lvs`, `vgs` and `pvs`.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start lvm-shrink-remove
[student@workstation ~]$ ssh servera
```
This lab uses the **second empty disk**, normally `/dev/sdc` (setting `LAB_DISK2`). Setup erased it. Run `oslab finish` for any other storage lab first. XFS cannot be shrunk, which is why this lab uses ext4.

## Instructions
1. **Create the volume group vgtmp on /dev/sdc**
   LVM has three layers. A **physical volume** (PV) is a disk or partition prepared for LVM. A **volume group** (VG) pools one or more PVs. **Logical volumes** (LVs) are cut from the pool and used like disks.
   Create the PV with `pvcreate /dev/sdc`, then the VG with `vgcreate vgtmp /dev/sdc`. Use `sudo`, and check with `vgs`.
   ```
   [student@servera ~]$ sudo pvcreate /dev/sdc
   [student@servera ~]$ sudo vgcreate vgtmp /dev/sdc
   [student@servera ~]$ sudo vgs
   ```
2. **Create the logical volumes lvdata (400 MiB) and lvold (100 MiB)**
   `lvcreate -n NAME -L SIZE VG` creates a logical volume. Create `lvdata` with **400 MiB** and `lvold` with **100 MiB** in `vgtmp`. The size suffix `M` means MiB. Check with `sudo lvs`.
   ```
   [student@servera ~]$ sudo lvcreate -n lvdata -L 400M vgtmp
   [student@servera ~]$ sudo lvcreate -n lvold -L 100M vgtmp
   [student@servera ~]$ sudo lvs vgtmp
   ```
3. **Create an ext4 file system on lvdata and mount it on /lvtmp**
   A logical volume is a block device at `/dev/vgtmp/lvdata`. Format it with `mkfs.ext4`, create the mount point `/lvtmp` and mount it there (a normal mount is enough, no `/etc/fstab` entry is needed here).
   ```
   [student@servera ~]$ sudo mkfs.ext4 /dev/vgtmp/lvdata
   [student@servera ~]$ sudo mkdir /lvtmp
   [student@servera ~]$ sudo mount /dev/vgtmp/lvdata /lvtmp
   [student@servera ~]$ df -hT /lvtmp
   ```
4. **Shrink lvdata to 250 MiB together with its file system**
   Shrinking is risky: the file system must be made smaller **before** the volume. `lvreduce -r -L 250M vgtmp/lvdata` does both in the right order (`-r` calls the file system resize tool, which unmounts and remounts the volume for ext4). Without `-r` you could cut off data.
   `lvreduce` warns that data may be lost and asks you to confirm: answer `y`. Then check with `sudo lvs` and `df -h /lvtmp`.
   ```
   [student@servera ~]$ sudo lvreduce -r -L 250M vgtmp/lvdata
   [student@servera ~]$ sudo lvs vgtmp
   [student@servera ~]$ df -h /lvtmp
   ```
5. **Rename lvold to lvarchive**
   `lvrename VG OLDNAME NEWNAME` changes the name of a logical volume without touching its data. The device path changes from `/dev/vgtmp/lvold` to `/dev/vgtmp/lvarchive`.
   ```
   [student@servera ~]$ sudo lvrename vgtmp lvold lvarchive
   [student@servera ~]$ sudo lvs vgtmp
   ```
6. **Save the logical volume list in ~/lvs.txt**
   Save the output of `sudo lvs vgtmp` in `/home/student/lvs.txt` (also written `~/lvs.txt`). It shows each volume with its size, so you can see the effect of the shrink.
   ```
   [student@servera ~]$ sudo lvs vgtmp > ~/lvs.txt
   [student@servera ~]$ cat ~/lvs.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade lvm-shrink-remove
[student@workstation ~]$ oslab finish lvm-shrink-remove
```
