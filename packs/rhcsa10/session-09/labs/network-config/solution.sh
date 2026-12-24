#!/usr/bin/env bash
# Walkthrough for network-config. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start network-config
ssh servera

# List your devices, connections and addresses
nmcli device status
nmcli connection show
ip -br addr

# Create the connection labnet on a dummy interface dummy1 with the address 10.99.0.1/24
sudo nmcli connection add type dummy ifname dummy1 con-name labnet ipv4.method manual ipv4.addresses 10.99.0.1/24

# Add the second address 10.99.0.2/24 to labnet
sudo nmcli connection modify labnet +ipv4.addresses 10.99.0.2/24

# Set the DNS server 10.99.0.53 and search domain lab.example.com on labnet
sudo nmcli connection modify labnet ipv4.dns 10.99.0.53 ipv4.dns-search lab.example.com

# Bring labnet up and check the addresses
sudo nmcli connection up labnet
ip -br addr show dummy1

# Add the name app.lab.example.com (alias app) for 10.99.0.10 to /etc/hosts
echo "10.99.0.10 app.lab.example.com app" | sudo tee -a /etc/hosts
getent hosts app

# Grade on workstation
oslab grade network-config

