# Guided exercise: autofs-wildcard

## Outcomes
- Write a master map and an indirect map for autofs.
- Use a wildcard key (`*`) and the `&` substitution.
- Check that mounts happen on first access.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start autofs-wildcard
[student@workstation ~]$ ssh servera
```
Setup prepared **serverb** as an NFS server that exports `/export/homes` with the directories `user1` and `user2`, each with a file `hello.txt`. On servera it installed `autofs` and removed earlier maps.

## Instructions
1. **Create the master map /etc/auto.master.d/homes.autofs for /remote**
   The **master map** tells autofs which directories it controls and which map describes them. Files ending in `.autofs` in `/etc/auto.master.d/` are read automatically. Each line is the **mount point** and the **map file**.
   Create `/etc/auto.master.d/homes.autofs` with the line:
   `/remote  /etc/auto.homes`
   Use `sudo tee`. autofs creates `/remote` itself.
   ```
   [student@servera ~]$ echo '/remote  /etc/auto.homes' | sudo tee /etc/auto.master.d/homes.autofs
   ```
2. **Create /etc/auto.homes with a wildcard entry for serverb:/export/homes**
   An **indirect map** has one line per key: key, options, location. A key of `*` matches **any** name, and `&` in the location repeats the key. So one line serves every user directory:
   `*  -rw,sync  serverb:/export/homes/&`
   When you open `/remote/user1`, autofs mounts `serverb:/export/homes/user1` there. Create the file with `sudo tee`.
   ```
   [student@servera ~]$ echo '*  -rw,sync  serverb:/export/homes/&' | sudo tee /etc/auto.homes
   ```
3. **Enable and start autofs**
   Start the service with `sudo systemctl enable --now autofs`. autofs reads the master map when it starts, so restart it (`sudo systemctl restart autofs`) after any later change to a master map file.
   ```
   [student@servera ~]$ sudo systemctl enable --now autofs
   [student@servera ~]$ systemctl is-active autofs
   ```
4. **Read /remote/user1/hello.txt and save it in ~/user1.txt**
   Directories under `/remote` do not exist until you use them. Just read the file: `cat /remote/user1/hello.txt`. The first access triggers the mount. Save the content in `/home/student/user1.txt` (also written `~/user1.txt`). Afterwards `findmnt /remote/user1` shows the NFS mount.
   ```
   [student@servera ~]$ cat /remote/user1/hello.txt > ~/user1.txt
   [student@servera ~]$ findmnt /remote/user1
   ```
5. **Read /remote/user2/hello.txt and save it in ~/user2.txt**
   The same map serves `user2` without any new line, because of the wildcard. Read `/remote/user2/hello.txt` and save the content in `/home/student/user2.txt` (also written `~/user2.txt`).
   ```
   [student@servera ~]$ cat /remote/user2/hello.txt > ~/user2.txt
   [student@servera ~]$ findmnt /remote/user2
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade autofs-wildcard
[student@workstation ~]$ oslab finish autofs-wildcard
```
