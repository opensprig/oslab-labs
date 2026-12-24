#!/usr/bin/env bash
# Walkthrough for mock-exam. Run on servera as student (root commands use sudo).
set -euo pipefail

# Take a snapshot, start the lab and log in to servera
oslab start mock-exam
ssh servera

# 1. Create the user examuser with UID 4000 and the password redhat123
sudo useradd -u 4000 examuser
echo redhat123 | sudo passwd --stdin examuser

# 2. Create the group examteam and make examuser a member
sudo groupadd examteam
sudo usermod -aG examteam examuser

# 3. Create /exam/data owned by root:examteam with mode 2770
sudo mkdir /exam/data
sudo chown root:examteam /exam/data
sudo chmod 2770 /exam/data

# 4. Install the packages tree and rsync
sudo dnf install -y tree rsync

# 5. Start httpd and enable it at boot
sudo systemctl enable --now httpd

# 6. Allow the http service in the firewall permanently
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --reload

# 7. Label /exam/web and its content httpd_sys_content_t permanently
sudo semanage fcontext -a -t httpd_sys_content_t "/exam/web(/.*)?"
sudo restorecon -Rv /exam/web

# 8. Schedule a daily job at 04:00 for examuser that runs: date >> /tmp/exam-date.log
echo "0 4 * * * date >> /tmp/exam-date.log" | sudo crontab -u examuser -

# 9. Set the time zone to Asia/Riyadh
sudo timedatectl set-timezone Asia/Riyadh

# 10. Make intranet.example.com resolve to 10.20.30.40
echo "10.20.30.40 intranet.example.com" | sudo tee -a /etc/hosts

# 11. Create a 200 MB logical volume lvexam in the volume group vgexam on /dev/sdb, with XFS, mounted permanently on /exam/lv
sudo pvcreate /dev/sdb
sudo vgcreate vgexam /dev/sdb
sudo lvcreate -n lvexam -L 200M vgexam
sudo mkfs.xfs /dev/vgexam/lvexam
sudo mkdir /exam/lv
echo "/dev/vgexam/lvexam /exam/lv xfs defaults 0 0" | sudo tee -a /etc/fstab
sudo systemctl daemon-reload
sudo mount -a

# Grade on workstation
oslab grade mock-exam

