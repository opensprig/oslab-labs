#!/usr/bin/env bash
# Walkthrough for partition-ext4. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start partition-ext4
ssh servera

# Create a GPT partition table and one partition of 400 MiB on /dev/sdc
lsblk /dev/sdc
sudo parted -s /dev/sdc mklabel gpt mkpart data2 ext4 1MiB 401MiB
sudo udevadm settle
lsblk /dev/sdc

# Create an ext4 file system with the label DATA2 on the partition
sudo mkfs.ext4 -L DATA2 /dev/sdc1
sudo blkid /dev/sdc1

# Mount it on /data2 by label, permanently
sudo mkdir /data2
echo 'LABEL=DATA2  /data2  ext4  defaults,nofail  0 2' | sudo tee -a /etc/fstab
sudo systemctl daemon-reload
sudo mount -a
findmnt /data2

# Save the usage of /data2 in ~/df.txt
df -hT /data2 > ~/df.txt
cat ~/df.txt

# Check the unmounted file system with e2fsck and save the result in ~/fsck.txt
sudo umount /data2
sudo e2fsck -f /dev/sdc1 | tee ~/fsck.txt
sudo mount -a
findmnt /data2

# Grade on workstation
oslab grade partition-ext4
