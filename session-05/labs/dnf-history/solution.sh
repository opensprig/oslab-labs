#!/usr/bin/env bash
# Walkthrough for dnf-history. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start dnf-history
ssh servera

# Find the package that provides /usr/sbin/semanage and save its name in ~/semanage-pkg.txt
dnf provides /usr/sbin/semanage
echo policycoreutils-python-utils > ~/semanage-pkg.txt

# Install zip and unzip with one dnf command
sudo dnf -y install zip unzip
rpm -q zip unzip

# Find the transaction ID that installed zip and save it in ~/zip-txn.txt
sudo dnf history
echo NUMBER > ~/zip-txn.txt   # use the real ID from the list instead of NUMBER

# Undo that transaction
sudo dnf -y history undo $(cat ~/zip-txn.txt)
rpm -q zip unzip

# Install the tree package from the file in ~/rpms
sudo dnf -y install ~/rpms/tree-*.rpm
rpm -q tree

# List all repositories in ~/repos.txt
dnf repolist --all > ~/repos.txt
cat ~/repos.txt

# Grade on workstation
oslab grade dnf-history
