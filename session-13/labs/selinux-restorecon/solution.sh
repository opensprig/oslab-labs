#!/usr/bin/env bash
# Walkthrough for selinux-restorecon. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start selinux-restorecon
ssh servera

# Move /tmp/page.html into /srv/web3
sudo mv /tmp/page.html /srv/web3/
ls -Z /srv/web3

# Repair the labels in /srv/web3 with restorecon
sudo restorecon -Rv /srv/web3
ls -Z /srv/web3

# Copy /tmp/page2.html into /srv/web3 with cp
sudo cp /tmp/page2.html /srv/web3/
ls -Z /srv/web3

# Save the listing with labels of /srv/web3 in ~/labels.txt
sudo ls -lZ /srv/web3 > ~/labels.txt
cat ~/labels.txt

# Save the default rule for /srv/web3 in ~/rule.txt
sudo semanage fcontext -l | grep web3 > ~/rule.txt
cat ~/rule.txt

# Grade on workstation
oslab grade selinux-restorecon
