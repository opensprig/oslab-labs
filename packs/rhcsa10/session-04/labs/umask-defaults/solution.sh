#!/usr/bin/env bash
# Walkthrough for umask-defaults. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start umask-defaults
ssh servera

# Save your current umask in ~/umask.txt
umask > ~/umask.txt
cat ~/umask.txt

# With umask 027, create the file a.txt and the directory d in ~/umaskdemo
mkdir ~/umaskdemo
(umask 027; touch ~/umaskdemo/a.txt; mkdir ~/umaskdemo/d)
ls -ld ~/umaskdemo/a.txt ~/umaskdemo/d

# With umask 077, create the file b.txt in ~/umaskdemo
(umask 077; touch ~/umaskdemo/b.txt)
ls -l ~/umaskdemo/b.txt

# Make umask 027 permanent for the user dana
echo 'umask 027' | sudo tee -a /home/dana/.bashrc
sudo tail -n 2 /home/dana/.bashrc

# Make umask 027 the default for every login with a file in /etc/profile.d
echo 'umask 027' | sudo tee /etc/profile.d/lab-umask.sh
cat /etc/profile.d/lab-umask.sh

# Grade on workstation
oslab grade umask-defaults
