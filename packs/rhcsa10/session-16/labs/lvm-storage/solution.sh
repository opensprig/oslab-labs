#!/usr/bin/env bash
# Walkthrough for lvm-storage. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start lvm-storage
ssh servera

# Create a physical volume on the first disk (/dev/sdb)
sudo pvcreate /dev/sdb

# Create the volume group vglab on it
sudo vgcreate vglab /dev/sdb

# Create a 300 MB logical volume lvdata in vglab
sudo lvcreate -n lvdata -L 300M vglab

# Format it with XFS and mount it on /lvdata permanently
sudo mkfs.xfs /dev/vglab/lvdata
sudo mkdir /lvdata
echo "/dev/vglab/lvdata /lvdata xfs defaults 0 0" | sudo tee -a /etc/fstab
sudo systemctl daemon-reload
sudo mount -a
findmnt /lvdata

# Add the second disk (/dev/sdc) to vglab
sudo pvcreate /dev/sdc
sudo vgextend vglab /dev/sdc
sudo vgs

# Grow lvdata by 300 MB together with its file system
sudo lvextend -L +300M -r /dev/vglab/lvdata
df -h /lvdata

# Grade on workstation
oslab grade lvm-storage

