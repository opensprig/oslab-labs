#!/usr/bin/env bash
# Walkthrough for basic-storage. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start basic-storage
ssh servera

# Find the empty disk
lsblk

# Create a GPT label, a 500 MiB partition and a 256 MiB swap partition
sudo parted /dev/sdb mklabel gpt
sudo parted /dev/sdb mkpart data xfs 1MiB 501MiB
sudo parted /dev/sdb mkpart swap linux-swap 501MiB 757MiB
sudo udevadm settle
lsblk /dev/sdb

# Create an XFS file system on the first partition
sudo mkfs.xfs /dev/sdb1

# Mount it on /data permanently using its UUID
sudo mkdir /data
UUID=$(sudo blkid -s UUID -o value /dev/sdb1)
echo "UUID=$UUID /data xfs defaults 0 0" | sudo tee -a /etc/fstab
sudo systemctl daemon-reload
sudo mount -a
findmnt /data

# Create swap on the second partition, activate it and make it permanent
sudo mkswap /dev/sdb2
UUID=$(sudo blkid -s UUID -o value /dev/sdb2)
echo "UUID=$UUID none swap defaults 0 0" | sudo tee -a /etc/fstab
sudo systemctl daemon-reload
sudo swapon -a
swapon --show

# Grade on workstation
oslab grade basic-storage

