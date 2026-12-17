#!/usr/bin/env bash
# Walkthrough for lvm-swap. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start lvm-swap
ssh servera

# Create the volume group vgswap on /dev/sdc
sudo pvcreate /dev/sdc
sudo vgcreate vgswap /dev/sdc
sudo vgs

# Create the logical volume lvswap of 200 MiB
sudo lvcreate -n lvswap -L 200M vgswap
sudo lvs vgswap

# Make it swap, activate it and add it to /etc/fstab
sudo mkswap /dev/vgswap/lvswap
sudo swapon /dev/vgswap/lvswap
echo '/dev/vgswap/lvswap  none  swap  defaults  0 0' | sudo tee -a /etc/fstab
sudo systemctl daemon-reload
swapon --show

# Grow lvswap by 100 MiB and use the new size
sudo swapoff /dev/vgswap/lvswap
sudo lvextend -L +100M /dev/vgswap/lvswap
sudo mkswap /dev/vgswap/lvswap
sudo swapon /dev/vgswap/lvswap
swapon --show

# Save the swap status in ~/swap-lv.txt
swapon --show > ~/swap-lv.txt
cat ~/swap-lv.txt

# Grade on workstation
oslab grade lvm-swap
