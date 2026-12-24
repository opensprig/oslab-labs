#!/usr/bin/env bash
# Walkthrough for rpm-dnf. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start rpm-dnf
ssh servera

# Find which package owns /etc/ssh/sshd_config and save the name in ~/owner.txt
rpm -qf /etc/ssh/sshd_config > ~/owner.txt
cat ~/owner.txt

# Create the repository file /etc/yum.repos.d/lab-local.repo
sudo tee /etc/yum.repos.d/lab-local.repo <<'EOF'
[lab-local]
name=Lab local repository
baseurl=file:///var/lab-repo
enabled=1
gpgcheck=0
EOF

# Confirm that lab-local is listed
dnf clean all
dnf repolist

# Install tree from the lab-local repository only
sudo dnf install -y --disablerepo='*' --enablerepo=lab-local tree

# Install lsof from the normal repositories
sudo dnf install -y lsof

# Look at the transaction history
dnf history

# Grade on workstation
oslab grade rpm-dnf

