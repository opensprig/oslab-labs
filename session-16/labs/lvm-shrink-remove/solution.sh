#!/usr/bin/env bash
# Walkthrough for lvm-shrink-remove. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start lvm-shrink-remove
ssh servera

# Create the volume group vgtmp on /dev/sdc
sudo pvcreate /dev/sdc
sudo vgcreate vgtmp /dev/sdc
sudo vgs

# Create the logical volumes lvdata (400 MiB) and lvold (100 MiB)
sudo lvcreate -n lvdata -L 400M vgtmp
sudo lvcreate -n lvold -L 100M vgtmp
sudo lvs vgtmp

# Create an ext4 file system on lvdata and mount it on /lvtmp
sudo mkfs.ext4 /dev/vgtmp/lvdata
sudo mkdir /lvtmp
sudo mount /dev/vgtmp/lvdata /lvtmp
df -hT /lvtmp

# Shrink lvdata to 250 MiB together with its file system
sudo lvreduce -r -L 250M vgtmp/lvdata
sudo lvs vgtmp
df -h /lvtmp

# Rename lvold to lvarchive
sudo lvrename vgtmp lvold lvarchive
sudo lvs vgtmp

# Save the logical volume list in ~/lvs.txt
sudo lvs vgtmp > ~/lvs.txt
cat ~/lvs.txt

# Grade on workstation
oslab grade lvm-shrink-remove
