#!/usr/bin/env bash
# Walkthrough for mount-by-uuid. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start mount-by-uuid
ssh servera

# Attach /var/lib/lab-data.img as a loop device
sudo losetup --find --show /var/lib/lab-data.img

# Save the UUID of the LABDATA file system in ~/data-uuid.txt
sudo blkid -s UUID -o value $(sudo blkid -L LABDATA) > ~/data-uuid.txt
cat ~/data-uuid.txt

# Mount the file system by UUID on /mnt/labdata
sudo mkdir /mnt/labdata
sudo mount UUID=$(cat ~/data-uuid.txt) /mnt/labdata
findmnt /mnt/labdata

# Create /mnt/labdata/notes.txt with the text mounted by uuid
echo 'mounted by uuid' | sudo tee /mnt/labdata/notes.txt
cat /mnt/labdata/notes.txt

# Find which process keeps /mnt/oldusb busy and save its PID in ~/busy.txt
sudo umount /mnt/oldusb
sudo fuser -vm /mnt/oldusb
pgrep -f 'sleep 100000' > ~/busy.txt
cat ~/busy.txt

# Stop that process and unmount /mnt/oldusb
sudo kill $(cat ~/busy.txt)
sudo umount /mnt/oldusb
findmnt /mnt/oldusb ; findmnt /mnt/labdata

# Grade on workstation
oslab grade mount-by-uuid
