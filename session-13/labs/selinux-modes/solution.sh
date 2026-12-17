#!/usr/bin/env bash
# Walkthrough for selinux-modes. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start selinux-modes
ssh servera

# Save the output of sestatus in ~/sestatus.txt
sestatus > ~/sestatus.txt
cat ~/sestatus.txt

# Switch to permissive mode, save getenforce in ~/mode-permissive.txt, then switch back to enforcing
sudo setenforce 0
getenforce | tee ~/mode-permissive.txt
sudo setenforce 1
getenforce

# Make sure the permanent mode in /etc/selinux/config is enforcing
grep '^SELINUX=' /etc/selinux/config
sudo sed -i 's/^SELINUX=.*/SELINUX=enforcing/' /etc/selinux/config

# Save the SELinux context of your own user in ~/user-label.txt
id -Z > ~/user-label.txt
cat ~/user-label.txt

# Save the context of the sshd process in ~/sshd-label.txt
ps -eZ | grep '[s]shd' > ~/sshd-label.txt
cat ~/sshd-label.txt

# Grade on workstation
oslab grade selinux-modes
