#!/usr/bin/env bash
# Walkthrough for nfs-persistent. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start nfs-persistent
ssh servera

# Create the mount point /mnt/nfsdata
showmount -e serverb
sudo mkdir /mnt/nfsdata

# Add the NFS mount of serverb:/export/data to /etc/fstab
echo 'serverb:/export/data  /mnt/nfsdata  nfs  defaults,_netdev  0 0' | sudo tee -a /etc/fstab
sudo systemctl daemon-reload

# Mount it with mount -a
sudo mount -a
findmnt /mnt/nfsdata

# Save the content of readme.txt from the share in ~/nfs-readme.txt
cat /mnt/nfsdata/readme.txt > ~/nfs-readme.txt
cat ~/nfs-readme.txt

# Save the mount line of the share in ~/nfs-mount.txt
mount | grep nfsdata > ~/nfs-mount.txt
cat ~/nfs-mount.txt

# Grade on workstation
oslab grade nfs-persistent
