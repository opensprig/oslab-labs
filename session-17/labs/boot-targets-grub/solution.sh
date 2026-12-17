#!/usr/bin/env bash
# Walkthrough for boot-targets-grub. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start boot-targets-grub
ssh servera

# Save the default target in ~/default-target.txt
systemctl get-default > ~/default-target.txt
cat ~/default-target.txt

# Save the list of loaded targets in ~/targets.txt
systemctl list-units --type=target --no-pager > ~/targets.txt
cat ~/targets.txt

# Save the first 20 dependencies of multi-user.target in ~/deps.txt
systemctl list-dependencies multi-user.target --no-pager | head -n 20 > ~/deps.txt
cat ~/deps.txt

# Set GRUB_TIMEOUT=10 and regenerate the GRUB configuration
sudo sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=10/' /etc/default/grub
grep GRUB_TIMEOUT /etc/default/grub
sudo grub2-mkconfig -o /boot/grub2/grub.cfg

# Save the default boot entry in ~/grubby.txt
sudo grubby --info=DEFAULT > ~/grubby.txt
cat ~/grubby.txt

# Grade on workstation
oslab grade boot-targets-grub
