# Guided exercise: selinux-booleans

## Outcomes
- List booleans with `getsebool` and `semanage boolean -l`.
- Change a boolean for the running system with `setsebool`.
- Make a change permanent with `setsebool -P`.
- Read the current and the default value.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start selinux-booleans
[student@workstation ~]$ ssh servera
```
Setup installed `policycoreutils-python-utils` and put the booleans `httpd_can_network_connect`, `httpd_enable_cgi` and `ftpd_anon_write` in their defaults.

## Instructions
1. **Save the httpd booleans in ~/httpd-bools.txt**
   A **boolean** is an on/off switch in the policy that allows or blocks one kind of behaviour, for example whether a web server may connect to other network hosts. `getsebool -a` prints all of them as `name --> on|off`.
   Save only the booleans whose name starts with `httpd_` in `/home/student/httpd-bools.txt` (also written `~/httpd-bools.txt`).
   ```
   [student@servera ~]$ getsebool -a | grep '^httpd_' > ~/httpd-bools.txt
   [student@servera ~]$ wc -l ~/httpd-bools.txt
   ```
2. **Turn httpd_can_network_connect on permanently**
   Many applications need a boolean changed. `setsebool NAME on` changes it for the **running** system only. With `-P` the change is also written to disk and survives a reboot (it takes a few seconds). Use `sudo`.
   Turn `httpd_can_network_connect` on with `-P`.
   ```
   [student@servera ~]$ sudo setsebool -P httpd_can_network_connect on
   [student@servera ~]$ getsebool httpd_can_network_connect
   ```
3. **Turn ftpd_anon_write on for the running system only**
   Now change a boolean **without** `-P`. The value is on now but returns to the default at the next boot. `semanage boolean -l` shows two values for each boolean in the form `(current , default)`: after your change `ftpd_anon_write` shows `(on , off)`.
   Use `sudo setsebool ftpd_anon_write on`.
   ```
   [student@servera ~]$ sudo setsebool ftpd_anon_write on
   [student@servera ~]$ sudo semanage boolean -l | grep ^ftpd_anon_write
   ```
4. **Turn httpd_enable_cgi off permanently**
   A boolean can also be switched **off**. `httpd_enable_cgi` is on by default. Turn it off with `sudo setsebool -P httpd_enable_cgi off` and check the result with `getsebool`.
   ```
   [student@servera ~]$ sudo setsebool -P httpd_enable_cgi off
   [student@servera ~]$ getsebool httpd_enable_cgi
   ```
5. **Save the booleans you changed locally in ~/bools-local.txt**
   `semanage boolean -l -C` lists only the booleans whose permanent value is **different from the default**. It is the quickest way to review what an administrator has changed.
   Save its output in `/home/student/bools-local.txt` (also written `~/bools-local.txt`). It should include the two permanent changes you made.
   ```
   [student@servera ~]$ sudo semanage boolean -l -C > ~/bools-local.txt
   [student@servera ~]$ cat ~/bools-local.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade selinux-booleans
[student@workstation ~]$ oslab finish selinux-booleans
```
