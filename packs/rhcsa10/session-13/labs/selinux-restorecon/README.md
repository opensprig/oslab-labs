# Guided exercise: selinux-restorecon

## Outcomes
- Show labels with `ls -Z`.
- Explain why `mv` keeps the label and `cp` creates a new one.
- Repair labels with `restorecon`.
- Look up the default rule with `semanage fcontext -l`.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start selinux-restorecon
[student@workstation ~]$ ssh servera
```
Setup created the folder `/srv/web3` with a default rule that labels it `httpd_sys_content_t`, and the files `/tmp/page.html` and `/tmp/page2.html` (labelled `user_tmp_t`).

## Instructions
1. **Move /tmp/page.html into /srv/web3**
   Use `sudo mv` to move `/tmp/page.html` to `/srv/web3/page.html`. A **move** on the same file system only renames the file, so the file keeps the label it had: `user_tmp_t`. That is the wrong label for web content.
   Look at it with `ls -Z /srv/web3` before you go on.
   ```
   [student@servera ~]$ sudo mv /tmp/page.html /srv/web3/
   [student@servera ~]$ ls -Z /srv/web3
   ```
2. **Repair the labels in /srv/web3 with restorecon**
   `restorecon` sets the label of files to the one the **default rules** give them. For `/srv/web3` the rule says `httpd_sys_content_t`. Use `sudo restorecon -Rv /srv/web3`: `-R` goes through the folder tree and `-v` prints each change.
   The output shows `... from user_tmp_t to httpd_sys_content_t`.
   ```
   [student@servera ~]$ sudo restorecon -Rv /srv/web3
   [student@servera ~]$ ls -Z /srv/web3
   ```
3. **Copy /tmp/page2.html into /srv/web3 with cp**
   A **copy** creates a **new** file, and a new file gets the label of the folder it is created in. So `sudo cp /tmp/page2.html /srv/web3/` gives `httpd_sys_content_t` without any repair.
   Check with `ls -Z /srv/web3`: both files now have the right type.
   ```
   [student@servera ~]$ sudo cp /tmp/page2.html /srv/web3/
   [student@servera ~]$ ls -Z /srv/web3
   ```
4. **Save the listing with labels of /srv/web3 in ~/labels.txt**
   Save the output of `ls -lZ /srv/web3` in `/home/student/labels.txt` (also written `~/labels.txt`). You need `sudo`, because the folder belongs to root and normal users cannot read its security details.
   ```
   [student@servera ~]$ sudo ls -lZ /srv/web3 > ~/labels.txt
   [student@servera ~]$ cat ~/labels.txt
   ```
5. **Save the default rule for /srv/web3 in ~/rule.txt**
   `semanage fcontext -l` lists all default rules. The output is long, so filter it: `sudo semanage fcontext -l | grep web3`. The line shows the path pattern `/srv/web3(/.*)?`, the object type and the label.
   Save that line in `/home/student/rule.txt` (also written `~/rule.txt`).
   ```
   [student@servera ~]$ sudo semanage fcontext -l | grep web3 > ~/rule.txt
   [student@servera ~]$ cat ~/rule.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade selinux-restorecon
[student@workstation ~]$ oslab finish selinux-restorecon
```
