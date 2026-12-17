#!/usr/bin/env bash
# Walkthrough for mock-exam-3. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start mock-exam-3
ssh servera

# 1. Create the user auditor with UID 6100, the shell /sbin/nologin and a password maximum age of 45 days
sudo useradd -u 6100 -s /sbin/nologin auditor
sudo chage -M 45 auditor

# 2. Make the systemd journal persistent
sudo mkdir -p /var/log/journal
sudo systemctl restart systemd-journald
sudo journalctl --flush

# 3. Serve /exam3/site on port 8083 with Apache
sudo tee /etc/httpd/conf.d/exam3.conf <<'EOF'
Listen 8083
<VirtualHost *:8083>
    DocumentRoot /exam3/site
    <Directory /exam3/site>
        Require all granted
    </Directory>
</VirtualHost>
EOF
sudo semanage port -a -t http_port_t -p tcp 8083
sudo semanage fcontext -a -t httpd_sys_content_t '/exam3/site(/.*)?'
sudo restorecon -Rv /exam3/site
sudo firewall-cmd --permanent --add-port=8083/tcp
sudo firewall-cmd --reload
sudo systemctl enable --now httpd

# 4. Create a logical volume data of 300 MiB in the volume group vgexam3 on the first extra disk, with XFS, mounted permanently on /exam3/data
sudo pvcreate /dev/sdb
sudo vgcreate vgexam3 /dev/sdb
sudo lvcreate -n data -L 300M vgexam3
sudo mkfs.xfs /dev/vgexam3/data
sudo mkdir -p /exam3/data
echo '/dev/vgexam3/data  /exam3/data  xfs  defaults  0 0' | sudo tee -a /etc/fstab
sudo systemctl daemon-reload
sudo mount -a

# 5. Extend data to 450 MiB, including its file system
sudo lvextend -r -L 450M /dev/vgexam3/data
df -h /exam3/data

# 6. Create the compressed archive /exam3/backup.tar.gz with the content of /etc/ssh
sudo tar czf /exam3/backup.tar.gz /etc/ssh
tar tzf /exam3/backup.tar.gz | head

# 7. Save the list of files owned by student in /home/student in /exam3/student-files.txt
sudo find /home/student -user student -type f > /exam3/student-files.txt

# 8. Turn the SELinux boolean httpd_can_network_connect_db on permanently
sudo setsebool -P httpd_can_network_connect_db on

# 9. Make exam3.example.com resolve to 10.30.30.30
echo '10.30.30.30 exam3.example.com' | sudo tee -a /etc/hosts

# 10. Start sleep 7777 in the background as root with niceness 5
sudo nice -n 5 sleep 7777 &

# 11. Create the service exam3.service that runs /usr/bin/sleep 100000, enabled and running
sudo tee /etc/systemd/system/exam3.service <<'EOF'
[Unit]
Description=Exam 3 service

[Service]
ExecStart=/usr/bin/sleep 100000

[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now exam3

# 12. Make umask 027 the default for all users through /etc/profile.d/exam3.sh
echo 'umask 027' | sudo tee /etc/profile.d/exam3.sh

# Grade on workstation
oslab grade mock-exam-3
