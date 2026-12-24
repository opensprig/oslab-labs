#!/usr/bin/env bash
# Run on control as student. The walkthrough, run by `oslab verify`.
set -euo pipefail
mkdir -p ~/ansible
cd ~/ansible
cat > ansible.cfg <<'CFG'
[defaults]
inventory = ./inventory
remote_user = student
host_key_checking = False

[privilege_escalation]
become = true
become_method = sudo
become_ask_pass = false
CFG
cat > inventory <<'INV'
[dev]
node1

[prod]
node2

[webservers:children]
dev
prod
INV
ansible all -m ansible.builtin.ping
ansible webservers --list-hosts
