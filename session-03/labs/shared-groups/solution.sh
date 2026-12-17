#!/usr/bin/env bash
# Walkthrough for shared-groups. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start shared-groups
ssh servera

# Create the groups sales (GID 40001) and support
sudo groupadd -g 40001 sales
sudo groupadd support
getent group sales support

# Add anna and omar to sales as supplementary members
sudo usermod -aG sales anna
sudo usermod -aG sales omar
id anna ; id omar

# Make support the primary group of kate
sudo usermod -g support kate
id kate

# Create /srv/sales owned by group sales with mode 770
sudo mkdir /srv/sales
sudo chgrp sales /srv/sales
sudo chmod 770 /srv/sales
ls -ld /srv/sales

# Rename the group support to helpdesk
sudo groupmod -n helpdesk support
id kate

# Delete the unused group oldteam
getent group oldteam
sudo groupdel oldteam

# Grade on workstation
oslab grade shared-groups
