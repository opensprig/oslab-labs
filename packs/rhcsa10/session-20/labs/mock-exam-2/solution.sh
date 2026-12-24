#!/usr/bin/env bash
# Walkthrough for mock-exam-2. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start mock-exam-2
ssh servera

# 1. Create the group devs (GID 6000) and the users dev1 (UID 5001) and dev2 (UID 5002), both in devs, password redhat123
sudo groupadd -g 6000 devs
sudo useradd -u 5001 -G devs dev1
sudo useradd -u 5002 -G devs dev2
echo dev1:redhat123 | sudo chpasswd
echo dev2:redhat123 | sudo chpasswd

# 2. Create /exam2/shared owned by root:devs with mode 2770
sudo mkdir -p /exam2/shared
sudo chgrp devs /exam2/shared
sudo chmod 2770 /exam2/shared

# 3. Let the members of devs restart httpd with sudo without a password, and nothing else
echo '%devs ALL=(root) NOPASSWD: /usr/bin/systemctl restart httpd' | sudo tee /etc/sudoers.d/devs
sudo chmod 440 /etc/sudoers.d/devs
sudo visudo -cf /etc/sudoers.d/devs

# 4. Install the packages tmux and lsof
sudo dnf -y install tmux lsof

# 5. Set the time zone to Europe/London and use 172.25.250.9 as a time server
sudo timedatectl set-timezone Europe/London
echo 'server 172.25.250.9 iburst' | sudo tee -a /etc/chrony.conf
sudo systemctl enable --now chronyd
sudo systemctl restart chronyd

# 6. Create a 300 MiB partition on the first extra disk, format it ext4 with the label EXAM2 and mount it on /exam2/part permanently by UUID
sudo parted -s /dev/sdb mklabel gpt mkpart exam2 ext4 1MiB 301MiB
sudo mkfs.ext4 -L EXAM2 /dev/sdb1
sudo mkdir -p /exam2/part
UUID=$(sudo blkid -s UUID -o value /dev/sdb1)
echo "UUID=$UUID  /exam2/part  ext4  defaults  0 2" | sudo tee -a /etc/fstab
sudo systemctl daemon-reload
sudo mount -a

# 7. Create a 256 MiB swap file /swapfile-exam that is active now and at boot
sudo dd if=/dev/zero of=/swapfile-exam bs=1M count=256
sudo chmod 600 /swapfile-exam
sudo mkswap /swapfile-exam
sudo swapon /swapfile-exam
echo '/swapfile-exam  none  swap  defaults  0 0' | sudo tee -a /etc/fstab

# 8. Schedule a job for dev1: every 15 minutes run logger exam2
echo '*/15 * * * * logger exam2' | sudo crontab -u dev1 -
sudo crontab -u dev1 -l

# 9. Turn the SELinux boolean httpd_can_sendmail on permanently
sudo setsebool -P httpd_can_sendmail on

# 10. Open 8081/tcp and the service ntp permanently in the firewall
sudo firewall-cmd --permanent --add-port=8081/tcp
sudo firewall-cmd --permanent --add-service=ntp
sudo firewall-cmd --reload

# 11. Make files.example.com resolve to 10.20.40.50
echo '10.20.40.50 files.example.com' | sudo tee -a /etc/hosts
getent hosts files.example.com

# 12. Start sleep 9999 in the background as root with niceness 8
sudo nice -n 8 sleep 9999 &
ps -o pid,user,ni,cmd -C sleep

# Grade on workstation
oslab grade mock-exam-2
