# Guided exercise: selinux-denials

## Outcomes
- Recognise an SELinux problem: correct permissions, but access denied.
- Find AVC messages with `ausearch`.
- Read the source and target types in an AVC message.
- Fix the label with `semanage fcontext` and `restorecon`.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start selinux-denials
[student@workstation ~]$ ssh servera
```
Setup installed and started Apache, published the folder `/srv/blog` at `http://localhost/blog/`, and requested the page once, which SELinux blocked. The file permissions are correct.

## Instructions
1. **Request http://localhost/blog/ with curl and confirm the 403 error**
   Run `curl -i http://localhost/blog/`. The first line of the answer is `HTTP/1.1 403 Forbidden`. File permissions allow reading (`ls -l /srv/blog` shows read access for everyone), and Apache's own configuration allows the directory (`Require all granted`). When both are right, suspect SELinux.
   There is nothing to save in this step.
   ```
   [student@servera ~]$ curl -i http://localhost/blog/
   [student@servera ~]$ ls -l /srv/blog
   ```
2. **Find the denial in the audit log and save it in ~/avc.txt**
   SELinux writes every denial to the audit log as an **AVC** message. Search for them with `sudo ausearch -m avc -ts recent`. (`-m avc` selects the message type, `-ts recent` means the last ten minutes.) Look for `comm="httpd"` and `denied { getattr }` or `{ read }`.
   Save the output in `/home/student/avc.txt` (also written `~/avc.txt`). If it is empty, request the page again with `curl` and search again.
   ```
   [student@servera ~]$ sudo ausearch -m avc -ts recent > ~/avc.txt
   [student@servera ~]$ cat ~/avc.txt
   ```
3. **Write the target type of the denied file in ~/denied-type.txt**
   An AVC message contains `scontext=` (the **source**: who asked, here `httpd_t`) and `tcontext=` (the **target**: the object, with its type as the third part, like `something_t`). The target type of `/srv/blog/index.html` is the wrong label.
   Write **only that type name** (for example `name_t`) in `/home/student/denied-type.txt` (also written `~/denied-type.txt`).
   ```
   [student@servera ~]$ grep -o 'tcontext=[^ ]*' ~/avc.txt | head -1
   [student@servera ~]$ sudo ls -Zd /srv/blog
   # write the type name (third part of the context) into the file
   [student@servera ~]$ echo TYPE > ~/denied-type.txt   # replace TYPE with the real type name
   ```
4. **Label /srv/blog and its content httpd_sys_content_t permanently**
   Make the fix permanent in two steps. First add a **default rule** with `semanage fcontext -a -t httpd_sys_content_t "/srv/blog(/.*)?"` (the pattern covers the folder and everything below it). A rule alone does not change existing files, so second apply it with `restorecon -Rv /srv/blog`.
   Do not use `chcon`: its change would be lost at the next relabel.
   ```
   [student@servera ~]$ sudo semanage fcontext -a -t httpd_sys_content_t '/srv/blog(/.*)?'
   [student@servera ~]$ sudo restorecon -Rv /srv/blog
   [student@servera ~]$ ls -Zd /srv/blog
   ```
5. **Request the page again and check that it works**
   Run `curl http://localhost/blog/` again. It should print `blog page`, which is the content of the file. SELinux stayed in enforcing mode the whole time: you fixed the **label**, you did not turn off protection.
   ```
   [student@servera ~]$ curl http://localhost/blog/
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade selinux-denials
[student@workstation ~]$ oslab finish selinux-denials
```
