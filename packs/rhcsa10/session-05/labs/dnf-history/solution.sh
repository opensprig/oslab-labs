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
sudo dnf history list
# Read the ID of the line that installed zip and unzip, then: echo ID > ~/zip-txn.txt
# The loop below finds it the same way (so the walkthrough can run on its own).
for id in $(sudo dnf history list | awk '$1 ~ /^[0-9]+$/ {print $1}'); do
  info="$(sudo dnf history info "$id")"
  if grep -Eq 'Install[[:space:]]+zip-' <<<"$info"; then echo "$id" > ~/zip-txn.txt; break; fi
done
cat ~/zip-txn.txt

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
