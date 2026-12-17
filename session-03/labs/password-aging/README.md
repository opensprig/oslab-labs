# Guided exercise: password-aging

## Outcomes
- Set the minimum, maximum and warning periods for a password with `chage`.
- Force a user to change the password at the next login.
- Change the defaults that new accounts receive in `/etc/login.defs`.
- Read the aging data of an account.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start password-aging
[student@workstation ~]$ ssh servera
```
Setup created the users `ravi` and `lena` (password `redhat123`). It also saved a copy of `/etc/login.defs` so the lab can be reset.

## Instructions
1. **Give ravi a minimum of 2 days, a maximum of 60 days and a warning of 10 days**
   Password aging has three numbers you set per account: the **minimum** days between password changes, the **maximum** days a password may be used, and the **warning** days before it expires.
   Set them for the user `ravi` in one `chage` command: minimum 2, maximum 60, warning 10. Use `sudo`, because only root can change another user's aging data.
   ```
   [student@servera ~]$ sudo chage -m 2 -M 60 -W 10 ravi
   [student@servera ~]$ sudo chage -l ravi
   ```
2. **Force lena to change her password at the next login**
   Set the date of the last password change to day zero. The system then treats her password as expired and asks for a new one at the next login.
   Use `chage` with the option that sets the last-change date, and give it the value `0`.
   ```
   [student@servera ~]$ sudo chage -d 0 lena
   [student@servera ~]$ sudo chage -l lena
   ```
3. **Set the account of ravi to expire on 2031-06-30**
   An account expiry date is different from password aging: after that date the whole account is disabled, whatever the password state.
   Set the expiry of `ravi` to `2031-06-30` with `chage -E`, then read it back with `chage -l`.
   ```
   [student@servera ~]$ sudo chage -E 2031-06-30 ravi
   [student@servera ~]$ sudo chage -l ravi
   ```
4. **Change the defaults for new users: maximum 90 days, minimum 1 day**
   The file `/etc/login.defs` holds the defaults that `useradd` copies into every **new** account. Open it with `sudo vim` (or use `sed`) and set `PASS_MAX_DAYS` to `90` and `PASS_MIN_DAYS` to `1`. Leave the other lines as they are.
   Existing accounts keep their own values, so this change only affects users you create afterwards.
   ```
   [student@servera ~]$ sudo sed -i -E 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS   90/; s/^PASS_MIN_DAYS.*/PASS_MIN_DAYS   1/' /etc/login.defs
   [student@servera ~]$ grep -E '^PASS_(MAX|MIN)_DAYS' /etc/login.defs
   ```
5. **Create the user newhire and check that it received the new defaults**
   Create `newhire` with `useradd`, then run `sudo chage -l newhire`. The maximum number of days should be **90** and the minimum **1**, because the account was created after your change in `/etc/login.defs`.
   Compare with `ravi`, who was created before the change and has her own values.
   ```
   [student@servera ~]$ sudo useradd newhire
   [student@servera ~]$ sudo chage -l newhire
   ```
6. **Save the aging details of ravi in ~/ravi-aging.txt**
   `chage -l` prints the aging data in readable form. Save its output for `ravi` in `/home/student/ravi-aging.txt` (also written `~/ravi-aging.txt`). You need `sudo` to read it, and you can redirect with `|` and `tee`, or run the redirect in a root shell.
   The file must show the maximum of 60 days you set in the first task.
   ```
   [student@servera ~]$ sudo chage -l ravi | tee ~/ravi-aging.txt >/dev/null
   [student@servera ~]$ cat ~/ravi-aging.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade password-aging
[student@workstation ~]$ oslab finish password-aging
```
