#!/usr/bin/env bash
# Walkthrough for media-and-flatpak. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start media-and-flatpak
ssh servera

# Attach /var/lib/lab-usb.img as a loop device and note its name
sudo losetup --find --show /var/lib/lab-usb.img

# Identify the filesystem type and label
lsblk -f
sudo blkid

# Mount it on /mnt/labusb and leave it mounted
sudo mkdir /mnt/labusb
sudo mount LABEL=LABUSB /mnt/labusb
findmnt /mnt/labusb

# Find report-2025.txt on the disk and save its full path in ~/found.txt
find /mnt/labusb -name "report-2025.txt" > ~/found.txt
cat ~/found.txt

# Copy hello.txt from the disk to ~/hello.copy
cp /mnt/labusb/hello.txt ~/hello.copy

# Add the Flathub remote for the whole system
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak remotes

# Grade on workstation
oslab grade media-and-flatpak

