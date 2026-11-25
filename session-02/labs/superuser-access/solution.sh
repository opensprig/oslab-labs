#!/usr/bin/env bash
# Walkthrough for superuser-access. Run on servera as student.
set -euo pipefail

id                                   # 1 student is in the wheel group
sudo -l
sudo whoami                          # 3 prints root
sudo -u devuser whoami               #   prints devuser
sudo usermod -aG wheel devuser       # 5 -a appends, -G lists the supplementary groups
id devuser
# 7 Safe way to create the drop-in: write it to a temp file, validate it, then install it.
tmp="$(mktemp)"
echo 'opsuser ALL=(root) /usr/bin/systemctl status sshd' > "$tmp"
sudo visudo -cf "$tmp"
sudo install -m 0440 -o root -g root "$tmp" /etc/sudoers.d/opsuser
rm -f "$tmp"
sudo -l -U opsuser
