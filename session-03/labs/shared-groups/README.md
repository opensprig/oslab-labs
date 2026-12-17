# Guided exercise: shared-groups

## Outcomes
- Create groups with a chosen GID using `groupadd`.
- Add users to a group without removing their other groups.
- Change a primary group, rename a group and delete an empty group.
- Give a group access to a directory.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start shared-groups
[student@workstation ~]$ ssh servera
```
Setup created the users `anna`, `omar` and `kate` (password `redhat123`) and an empty group named `oldteam`.

## Instructions
1. **Create the groups sales (GID 40001) and support**
   Create two groups. `sales` must have the group ID **40001**, which you set with an option of `groupadd`. For `support` let the system choose the ID.
   Check both in `/etc/group` afterwards with `getent group`.
   ```
   [student@servera ~]$ sudo groupadd -g 40001 sales
   [student@servera ~]$ sudo groupadd support
   [student@servera ~]$ getent group sales support
   ```
2. **Add anna and omar to sales as supplementary members**
   A **supplementary** group is an extra group a user belongs to besides the primary one. Add `anna` and `omar` to `sales`.
   Use the option that **appends** (`-aG` on `usermod`). Without `-a` the command replaces all of the user's supplementary groups, which is a common mistake.
   ```
   [student@servera ~]$ sudo usermod -aG sales anna
   [student@servera ~]$ sudo usermod -aG sales omar
   [student@servera ~]$ id anna ; id omar
   ```
3. **Make support the primary group of kate**
   The primary group is the group given to new files that a user creates. Change the primary group of `kate` to `support` (lowercase `-g` on `usermod`).
   Then run `id kate`: the `gid=` part should now show `support`.
   ```
   [student@servera ~]$ sudo usermod -g support kate
   [student@servera ~]$ id kate
   ```
4. **Create /srv/sales owned by group sales with mode 770**
   Create the directory `/srv/sales`, give it to the group `sales` (keep `root` as the owner) and allow the owner and the group full access while others get nothing.
   The result of `ls -ld /srv/sales` should start with `drwxrwx---`. Members of `sales` (anna and omar) can then write there, and kate cannot.
   ```
   [student@servera ~]$ sudo mkdir /srv/sales
   [student@servera ~]$ sudo chgrp sales /srv/sales
   [student@servera ~]$ sudo chmod 770 /srv/sales
   [student@servera ~]$ ls -ld /srv/sales
   ```
5. **Rename the group support to helpdesk**
   Renaming a group keeps its GID, so every member and every file owner stays the same. Use `groupmod` with the option for a new name.
   After the rename `id kate` should show the primary group `helpdesk`.
   ```
   [student@servera ~]$ sudo groupmod -n helpdesk support
   [student@servera ~]$ id kate
   ```
6. **Delete the unused group oldteam**
   The group `oldteam` has no members and owns no files, so it is safe to remove. Delete it with `groupdel`.
   A group cannot be deleted while it is still the primary group of a user, which is why you check first with `getent group oldteam`.
   ```
   [student@servera ~]$ getent group oldteam
   [student@servera ~]$ sudo groupdel oldteam
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade shared-groups
[student@workstation ~]$ oslab finish shared-groups
```
