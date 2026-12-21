#!/usr/bin/env bash
# Walkthrough for rpm-query. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start rpm-query
ssh servera

# Find the package that owns /usr/bin/passwd and save it in ~/pkg-owner.txt
rpm -qf /usr/bin/passwd > ~/pkg-owner.txt
cat ~/pkg-owner.txt

# List the configuration files of openssh-server in ~/sshd-files.txt
rpm -qc openssh-server > ~/sshd-files.txt
cat ~/sshd-files.txt

# Save the version of the installed bash package in ~/bash-version.txt
rpm -q --qf '%{VERSION}\n' bash > ~/bash-version.txt
cat ~/bash-version.txt

# Verify the logrotate package and save the output in ~/verify.txt
# rpm -V exits with an error when it finds a change (that is what we are looking for), so || true lets the walkthrough go on
sudo rpm -V logrotate | tee ~/verify.txt || true

# Remove the lab edit from /etc/logrotate.conf
sudo sed -i '/# lab edit/d' /etc/logrotate.conf
sudo rpm -V logrotate || true   # the file's date still differs (T); the S and 5 marks are gone

# List the files inside the tree package file in ~/tree-files.txt
ls ~/rpms
rpm -qlp ~/rpms/tree-*.rpm > ~/tree-files.txt
cat ~/tree-files.txt

# Check the signature of the tree package file in ~/tree-check.txt
rpm -K ~/rpms/tree-*.rpm > ~/tree-check.txt
cat ~/tree-check.txt

# Grade on workstation
oslab grade rpm-query
