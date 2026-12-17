# Guided exercise: mock-exam-3

## Outcomes
- Complete twelve administration tasks without step-by-step help.
- Combine services, SELinux and the firewall in one task.
- Check your own work before grading.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start mock-exam-3
[student@workstation ~]$ ssh servera
```
This is an exam-style lab: each task states **what** the system must look like, not how to do it. It uses the first extra disk of servera (normally `/dev/sdb`) and erases it. Servera must be registered so that packages can be installed.

## Instructions
1. **1. Create the user auditor with UID 6100, the shell /sbin/nologin and a password maximum age of 45 days**
   The user `auditor` has UID **6100** and cannot log in interactively (shell `/sbin/nologin`). Its password must be changed at least every **45** days.
   ```
   [student@servera ~]$ sudo useradd -u 6100 -s /sbin/nologin auditor
   [student@servera ~]$ sudo chage -M 45 auditor
   ```
2. **2. Make the systemd journal persistent**
   Messages of the journal are kept on disk and survive a reboot. The directory `/var/log/journal` exists and journald is using it.
   ```
   [student@servera ~]$ sudo mkdir -p /var/log/journal
   [student@servera ~]$ sudo systemctl restart systemd-journald
   [student@servera ~]$ sudo journalctl --flush
   ```
3. **3. Serve /exam3/site on port 8083 with Apache**
   Apache listens on the TCP port **8083** and serves the content of `/exam3/site` as its document root. The service runs now and starts at boot. SELinux stays **enforcing**, and the firewall allows the port **permanently**. `curl http://localhost:8083/` must show the page.
   ```
   [student@servera ~]$ sudo tee /etc/httpd/conf.d/exam3.conf <<'EOF'
   [student@servera ~]$ Listen 8083
   [student@servera ~]$ <VirtualHost *:8083>
   [student@servera ~]$     DocumentRoot /exam3/site
   [student@servera ~]$     <Directory /exam3/site>
   [student@servera ~]$         Require all granted
   [student@servera ~]$     </Directory>
   [student@servera ~]$ </VirtualHost>
   [student@servera ~]$ EOF
   [student@servera ~]$ sudo semanage port -a -t http_port_t -p tcp 8083
   [student@servera ~]$ sudo semanage fcontext -a -t httpd_sys_content_t '/exam3/site(/.*)?'
   [student@servera ~]$ sudo restorecon -Rv /exam3/site
   [student@servera ~]$ sudo firewall-cmd --permanent --add-port=8083/tcp
   [student@servera ~]$ sudo firewall-cmd --reload
   [student@servera ~]$ sudo systemctl enable --now httpd
   ```
4. **4. Create a logical volume data of 300 MiB in the volume group vgexam3 on the first extra disk, with XFS, mounted permanently on /exam3/data**
   The volume group `vgexam3` uses the whole first extra disk (`/dev/sdb`, or `LAB_DISK1`). The logical volume `data` has **300 MiB** and an **XFS** file system, and is mounted on `/exam3/data` at every boot.
   ```
   [student@servera ~]$ sudo pvcreate /dev/sdb
   [student@servera ~]$ sudo vgcreate vgexam3 /dev/sdb
   [student@servera ~]$ sudo lvcreate -n data -L 300M vgexam3
   [student@servera ~]$ sudo mkfs.xfs /dev/vgexam3/data
   [student@servera ~]$ sudo mkdir -p /exam3/data
   [student@servera ~]$ echo '/dev/vgexam3/data  /exam3/data  xfs  defaults  0 0' | sudo tee -a /etc/fstab
   [student@servera ~]$ sudo systemctl daemon-reload
   [student@servera ~]$ sudo mount -a
   ```
5. **5. Extend data to 450 MiB, including its file system**
   The volume `data` is **450 MiB** and the file system on it uses the whole volume. The volume stays mounted.
   ```
   [student@servera ~]$ sudo lvextend -r -L 450M /dev/vgexam3/data
   [student@servera ~]$ df -h /exam3/data
   ```
6. **6. Create the compressed archive /exam3/backup.tar.gz with the content of /etc/ssh**
   The file `/exam3/backup.tar.gz` is a gzip-compressed tar archive that contains the directory `/etc/ssh` with its files.
   ```
   [student@servera ~]$ sudo tar czf /exam3/backup.tar.gz /etc/ssh
   [student@servera ~]$ tar tzf /exam3/backup.tar.gz | head
   ```
7. **7. Save the list of files owned by student in /home/student in /exam3/student-files.txt**
   The file `/exam3/student-files.txt` lists the **full path of every file** (not directories) under `/home/student` that is owned by the user `student`, one path per line. The list must include `/home/student/exam3-note.txt`.
   ```
   [student@servera ~]$ sudo find /home/student -user student -type f > /exam3/student-files.txt
   ```
8. **8. Turn the SELinux boolean httpd_can_network_connect_db on permanently**
   The boolean `httpd_can_network_connect_db` is on now and after a reboot.
   ```
   [student@servera ~]$ sudo setsebool -P httpd_can_network_connect_db on
   ```
9. **9. Make exam3.example.com resolve to 10.30.30.30**
   The name `exam3.example.com` resolves to `10.30.30.30` on servera, without DNS.
   ```
   [student@servera ~]$ echo '10.30.30.30 exam3.example.com' | sudo tee -a /etc/hosts
   ```
10. **10. Start sleep 7777 in the background as root with niceness 5**
   A process `sleep 7777` is running and belongs to **root**. Its niceness is **5**.
   ```
   [student@servera ~]$ sudo nice -n 5 sleep 7777 &
   ```
11. **11. Create the service exam3.service that runs /usr/bin/sleep 100000, enabled and running**
   A systemd service named `exam3.service` runs `/usr/bin/sleep 100000`. It is **running now** and **starts at boot**.
   ```
   [student@servera ~]$ sudo tee /etc/systemd/system/exam3.service <<'EOF'
   [student@servera ~]$ [Unit]
   [student@servera ~]$ Description=Exam 3 service
   [student@servera ~]$ 
   [student@servera ~]$ [Service]
   [student@servera ~]$ ExecStart=/usr/bin/sleep 100000
   [student@servera ~]$ 
   [student@servera ~]$ [Install]
   [student@servera ~]$ WantedBy=multi-user.target
   [student@servera ~]$ EOF
   [student@servera ~]$ sudo systemctl daemon-reload
   [student@servera ~]$ sudo systemctl enable --now exam3
   ```
12. **12. Make umask 027 the default for all users through /etc/profile.d/exam3.sh**
   Every login shell sets the umask `027`, through the file `/etc/profile.d/exam3.sh` (not by editing `/etc/profile`).
   ```
   [student@servera ~]$ echo 'umask 027' | sudo tee /etc/profile.d/exam3.sh
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade mock-exam-3
[student@workstation ~]$ oslab finish mock-exam-3
```
