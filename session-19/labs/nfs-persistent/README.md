# Guided exercise: nfs-persistent

## Outcomes
- Show the exports of an NFS server.
- Add an NFS mount to `/etc/fstab` with `_netdev`.
- Mount everything in fstab with `mount -a` and verify it.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start nfs-persistent
[student@workstation ~]$ ssh servera
```
Setup prepared **serverb** as an NFS server that exports `/export/data`, and installed `nfs-utils` on servera. The export contains the file `readme.txt`.

## Instructions
1. **Create the mount point /mnt/nfsdata**
   An NFS share is mounted on an empty directory like any file system. Create `/mnt/nfsdata` on servera with `sudo mkdir`. Check what serverb offers first with `showmount -e serverb`: it lists `/export/data`.
   ```
   [student@servera ~]$ showmount -e serverb
   [student@servera ~]$ sudo mkdir /mnt/nfsdata
   ```
2. **Add the NFS mount of serverb:/export/data to /etc/fstab**
   An NFS line in `/etc/fstab` has the server and path as the device, the mount point, type `nfs`, options and two zeros:
   `serverb:/export/data  /mnt/nfsdata  nfs  defaults,_netdev  0 0`
   `_netdev` marks the mount as needing the network, so the system mounts it only after the network is up. Run `sudo systemctl daemon-reload` afterwards.
   ```
   [student@servera ~]$ echo 'serverb:/export/data  /mnt/nfsdata  nfs  defaults,_netdev  0 0' | sudo tee -a /etc/fstab
   [student@servera ~]$ sudo systemctl daemon-reload
   ```
3. **Mount it with mount -a**
   `sudo mount -a` mounts everything in fstab that is not mounted yet. It is also the safest way to test a new line **before** a reboot: if it fails, you see the error now.
   Check with `findmnt /mnt/nfsdata`: the type is `nfs4`.
   ```
   [student@servera ~]$ sudo mount -a
   [student@servera ~]$ findmnt /mnt/nfsdata
   ```
4. **Save the content of readme.txt from the share in ~/nfs-readme.txt**
   Read the file `/mnt/nfsdata/readme.txt` and save its content in `/home/student/nfs-readme.txt` (also written `~/nfs-readme.txt`). It proves that the share works for a normal user.
   ```
   [student@servera ~]$ cat /mnt/nfsdata/readme.txt > ~/nfs-readme.txt
   [student@servera ~]$ cat ~/nfs-readme.txt
   ```
5. **Save the mount line of the share in ~/nfs-mount.txt**
   `mount` with no arguments lists all mounts. Filter the line for your share (`mount | grep nfsdata`) and save it in `/home/student/nfs-mount.txt` (also written `~/nfs-mount.txt`). It shows the options used, such as `vers=4.2`.
   ```
   [student@servera ~]$ mount | grep nfsdata > ~/nfs-mount.txt
   [student@servera ~]$ cat ~/nfs-mount.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade nfs-persistent
[student@workstation ~]$ oslab finish nfs-persistent
```
