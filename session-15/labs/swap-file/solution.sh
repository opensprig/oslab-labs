#!/usr/bin/env bash
# Walkthrough for swap-file. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start swap-file
ssh servera

# Create the file /swapfile of 256 MiB
sudo dd if=/dev/zero of=/swapfile bs=1M count=256 status=progress
ls -lh /swapfile

# Set the permissions of /swapfile to 600 and make it swap
sudo chmod 600 /swapfile
sudo mkswap /swapfile

# Activate /swapfile with priority 10
sudo swapon -p 10 /swapfile
swapon --show

# Make it permanent in /etc/fstab
echo '/swapfile  none  swap  defaults,pri=10  0 0' | sudo tee -a /etc/fstab
sudo systemctl daemon-reload

# Save the swap status in ~/swap.txt
(swapon --show; free -m) > ~/swap.txt
cat ~/swap.txt

# Grade on workstation
oslab grade swap-file
