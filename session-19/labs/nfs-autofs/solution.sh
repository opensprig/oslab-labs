#!/usr/bin/env bash
# Walkthrough for nfs-autofs. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start nfs-autofs
ssh servera

# List the exports of serverb and save the output in ~/exports.txt
showmount -e serverb.lab.example.com | tee ~/exports.txt

# Mount the export on /mnt/nfs-test, read readme.txt, then unmount it
sudo mkdir /mnt/nfs-test
sudo mount -t nfs serverb.lab.example.com:/export/data /mnt/nfs-test
cat /mnt/nfs-test/readme.txt
sudo umount /mnt/nfs-test

# Create the master map /etc/auto.master.d/lab.autofs for /shares
echo "/shares /etc/auto.lab" | sudo tee /etc/auto.master.d/lab.autofs

# Create /etc/auto.lab with the key data for serverb:/export/data (rw,sync)
echo "data -rw,sync serverb.lab.example.com:/export/data" | sudo tee /etc/auto.lab

# Enable and start autofs
sudo systemctl enable --now autofs

# Read /shares/data/readme.txt and confirm the mount
cat /shares/data/readme.txt
findmnt /shares/data

# Grade on workstation
oslab grade nfs-autofs

