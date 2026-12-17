#!/usr/bin/env bash
# Walkthrough for shared-directory. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start shared-directory
ssh servera

# Create /srv/devshare owned by group dev with mode 2770
sudo mkdir /srv/devshare
sudo chgrp dev /srv/devshare
sudo chmod 2770 /srv/devshare
ls -ld /srv/devshare

# Create /srv/devshare/drop with setgid and the sticky bit (mode 3770)
sudo mkdir /srv/devshare/drop
sudo chgrp dev /srv/devshare/drop
sudo chmod 3770 /srv/devshare/drop
sudo ls -ld /srv/devshare/drop

# Give guest read-only access to /srv/devshare with an ACL
sudo setfacl -m u:guest:rX /srv/devshare
getfacl /srv/devshare

# Save the setuid files in /usr/bin in ~/suid.txt
find /usr/bin -perm -4000 > ~/suid.txt
cat ~/suid.txt

# Grade on workstation
oslab grade shared-directory
