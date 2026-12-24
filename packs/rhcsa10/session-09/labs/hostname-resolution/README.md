# Guided exercise: hostname-resolution

## Outcomes
- Add a static name to `/etc/hosts`.
- Explain how `/etc/nsswitch.conf` orders name sources.
- Read the DNS settings in `/etc/resolv.conf`.
- Use `getent hosts` and `hostnamectl`.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start hostname-resolution
[student@workstation ~]$ ssh servera
```
Setup removed earlier lab changes. The lab does not change the real host name of servera.

## Instructions
1. **Add the name labweb.example.com (alias labweb) for 10.99.0.50 to /etc/hosts**
   `/etc/hosts` is a plain file that maps addresses to names, and it is read before DNS. Each line has an address, the full name and any aliases. Append this line with `sudo`:
   `10.99.0.50 labweb.example.com labweb`
   Then test it with `getent hosts labweb`.
   ```
   [student@servera ~]$ echo '10.99.0.50 labweb.example.com labweb' | sudo tee -a /etc/hosts
   [student@servera ~]$ getent hosts labweb
   ```
2. **Save the hosts line of /etc/nsswitch.conf in ~/nss.txt**
   The file `/etc/nsswitch.conf` says **where** names are looked up and in what order. The line that starts with `hosts:` is the one for host names: usually `files` (the `/etc/hosts` file) comes before `dns`.
   Save that one line in `/home/student/nss.txt` (also written `~/nss.txt`), for example with `grep`.
   ```
   [student@servera ~]$ grep '^hosts' /etc/nsswitch.conf > ~/nss.txt
   [student@servera ~]$ cat ~/nss.txt
   ```
3. **Save the DNS servers in use in ~/resolv.txt**
   The resolver settings are in `/etc/resolv.conf`, which NetworkManager writes for you (do not edit it by hand). The `nameserver` lines list the DNS servers and `search` lists the default domains.
   Save the full content of the file in `/home/student/resolv.txt` (also written `~/resolv.txt`).
   ```
   [student@servera ~]$ cat /etc/resolv.conf > ~/resolv.txt
   [student@servera ~]$ cat ~/resolv.txt
   ```
4. **Set the pretty host name to Lab Server A**
   A system has a **static** name (set at boot, like `servera.lab.example.com`), a **transient** one and a **pretty** one, which is free text for people. Set only the pretty name, so the real host name stays as it is: `sudo hostnamectl set-hostname "Lab Server A" --pretty`.
   Check with `hostnamectl`.
   ```
   [student@servera ~]$ sudo hostnamectl set-hostname "Lab Server A" --pretty
   [student@servera ~]$ hostnamectl
   ```
5. **Save the IP address of servera in ~/servera-ip.txt**
   `getent hosts NAME` resolves a name the same way applications do, using the order from `/etc/nsswitch.conf`. Resolve `servera` and save **only the IP address** in `/home/student/servera-ip.txt` (also written `~/servera-ip.txt`).
   ```
   [student@servera ~]$ getent hosts servera | awk '{print $1}' > ~/servera-ip.txt
   [student@servera ~]$ cat ~/servera-ip.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade hostname-resolution
[student@workstation ~]$ oslab finish hostname-resolution
```
