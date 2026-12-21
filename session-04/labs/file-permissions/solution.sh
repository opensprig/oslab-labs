#!/usr/bin/env bash
# Walkthrough for file-permissions. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start file-permissions
ssh servera

# Add pat and sam to the group project
sudo usermod -aG project pat
sudo usermod -aG project sam

# Create /srv/project: owner root, group project, mode 2770
sudo mkdir /srv/project
sudo chown root:project /srv/project
sudo chmod 2770 /srv/project

# Create /srv/project/notes.txt with group project and mode 640
sudo touch /srv/project/notes.txt
sudo chgrp project /srv/project/notes.txt
sudo chmod 640 /srv/project/notes.txt

# Create /srv/project/run.sh owned by root:project with mode 750
sudo touch /srv/project/run.sh
sudo chown root:project /srv/project/run.sh
sudo chmod 750 /srv/project/run.sh

# Create /srv/shared where everyone can write but only owners delete
sudo mkdir /srv/shared
sudo chmod 1777 /srv/shared

# Set umask 027 for sam in his ~/.bashrc
echo "umask 027" | sudo tee -a /home/sam/.bashrc

# Check inheritance as pat
sudo -u pat touch /srv/project/pat.txt
sudo ls -l /srv/project

# Grade on workstation
oslab grade file-permissions

