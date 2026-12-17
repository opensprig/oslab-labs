# Guided exercise: mock-exam-2

## Outcomes
- Complete twelve administration tasks without step-by-step help.
- Use the manual pages and `--help` as you would in the real exam.
- Check your own work before grading.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start mock-exam-2
[student@workstation ~]$ ssh servera
```
This is an exam-style lab: each task states **what** the system must look like, not how to do it. It uses the first extra disk of servera (normally `/dev/sdb`) and erases it. Servera must be registered so that packages can be installed.

## Instructions
1. **1. Create the group devs (GID 6000) and the users dev1 (UID 5001) and dev2 (UID 5002), both in devs, password redhat123**
   The group `devs` has GID **6000**. `dev1` has UID **5001** and `dev2` has UID **5002**. Both users have `devs` as a supplementary group and the password `redhat123`.
   ```
   [student@servera ~]$ sudo groupadd -g 6000 devs
   [student@servera ~]$ sudo useradd -u 5001 -G devs dev1
   [student@servera ~]$ sudo useradd -u 5002 -G devs dev2
   [student@servera ~]$ echo dev1:redhat123 | sudo chpasswd
   [student@servera ~]$ echo dev2:redhat123 | sudo chpasswd
   ```
2. **2. Create /exam2/shared owned by root:devs with mode 2770**
   The directory `/exam2/shared` belongs to user `root` and group `devs`. Members of the group can work in it and new files keep the group `devs`. Others have no access.
   ```
   [student@servera ~]$ sudo mkdir -p /exam2/shared
   [student@servera ~]$ sudo chgrp devs /exam2/shared
   [student@servera ~]$ sudo chmod 2770 /exam2/shared
   ```
3. **3. Let the members of devs restart httpd with sudo without a password, and nothing else**
   Members of the group `devs` may run `/usr/bin/systemctl restart httpd` as root **without a password**. They must not get any other command through this rule. Put the rule in `/etc/sudoers.d/devs`. A syntax error in sudoers can lock you out, so check the file before you finish.
   ```
   [student@servera ~]$ echo '%devs ALL=(root) NOPASSWD: /usr/bin/systemctl restart httpd' | sudo tee /etc/sudoers.d/devs
   [student@servera ~]$ sudo chmod 440 /etc/sudoers.d/devs
   [student@servera ~]$ sudo visudo -cf /etc/sudoers.d/devs
   ```
4. **4. Install the packages tmux and lsof**
   Both packages must be installed.
   ```
   [student@servera ~]$ sudo dnf -y install tmux lsof
   ```
5. **5. Set the time zone to Europe/London and use 172.25.250.9 as a time server**
   The system time zone is `Europe/London`. chrony uses the server `172.25.250.9` with the `iburst` option, and `chronyd` is running and enabled.
   ```
   [student@servera ~]$ sudo timedatectl set-timezone Europe/London
   [student@servera ~]$ echo 'server 172.25.250.9 iburst' | sudo tee -a /etc/chrony.conf
   [student@servera ~]$ sudo systemctl enable --now chronyd
   [student@servera ~]$ sudo systemctl restart chronyd
   ```
6. **6. Create a 300 MiB partition on the first extra disk, format it ext4 with the label EXAM2 and mount it on /exam2/part permanently by UUID**
   Use the first extra disk of servera (`/dev/sdb`, or the value of `LAB_DISK1`). Make one partition of about **300 MiB** with an ext4 file system labelled `EXAM2`. Mount it on `/exam2/part` so that it is mounted at every boot, identified by its **UUID** in `/etc/fstab`.
   ```
   [student@servera ~]$ sudo parted -s /dev/sdb mklabel gpt mkpart exam2 ext4 1MiB 301MiB
   [student@servera ~]$ sudo mkfs.ext4 -L EXAM2 /dev/sdb1
   [student@servera ~]$ sudo mkdir -p /exam2/part
   [student@servera ~]$ UUID=$(sudo blkid -s UUID -o value /dev/sdb1)
   [student@servera ~]$ echo "UUID=$UUID  /exam2/part  ext4  defaults  0 2" | sudo tee -a /etc/fstab
   [student@servera ~]$ sudo systemctl daemon-reload
   [student@servera ~]$ sudo mount -a
   ```
7. **7. Create a 256 MiB swap file /swapfile-exam that is active now and at boot**
   The file `/swapfile-exam` is **256 MiB**, has mode `600`, is used as swap now, and is activated at every boot through `/etc/fstab`.
   ```
   [student@servera ~]$ sudo dd if=/dev/zero of=/swapfile-exam bs=1M count=256
   [student@servera ~]$ sudo chmod 600 /swapfile-exam
   [student@servera ~]$ sudo mkswap /swapfile-exam
   [student@servera ~]$ sudo swapon /swapfile-exam
   [student@servera ~]$ echo '/swapfile-exam  none  swap  defaults  0 0' | sudo tee -a /etc/fstab
   ```
8. **8. Schedule a job for dev1: every 15 minutes run logger exam2**
   The user `dev1` has a cron job that runs `logger exam2` **every 15 minutes**.
   ```
   [student@servera ~]$ echo '*/15 * * * * logger exam2' | sudo crontab -u dev1 -
   [student@servera ~]$ sudo crontab -u dev1 -l
   ```
9. **9. Turn the SELinux boolean httpd_can_sendmail on permanently**
   The boolean `httpd_can_sendmail` is on now and stays on after a reboot.
   ```
   [student@servera ~]$ sudo setsebool -P httpd_can_sendmail on
   ```
10. **10. Open 8081/tcp and the service ntp permanently in the firewall**
   The default zone allows the port `8081/tcp` and the service `ntp`. Both rules are active now and survive a reboot.
   ```
   [student@servera ~]$ sudo firewall-cmd --permanent --add-port=8081/tcp
   [student@servera ~]$ sudo firewall-cmd --permanent --add-service=ntp
   [student@servera ~]$ sudo firewall-cmd --reload
   ```
11. **11. Make files.example.com resolve to 10.20.40.50**
   The name `files.example.com` resolves to `10.20.40.50` on servera, without DNS.
   ```
   [student@servera ~]$ echo '10.20.40.50 files.example.com' | sudo tee -a /etc/hosts
   [student@servera ~]$ getent hosts files.example.com
   ```
12. **12. Start sleep 9999 in the background as root with niceness 8**
   A process `sleep 9999` is running in the background and belongs to **root**. Its niceness is **8**.
   ```
   [student@servera ~]$ sudo nice -n 8 sleep 9999 &
   [student@servera ~]$ ps -o pid,user,ni,cmd -C sleep
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade mock-exam-2
[student@workstation ~]$ oslab finish mock-exam-2
```
