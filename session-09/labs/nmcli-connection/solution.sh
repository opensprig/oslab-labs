#!/usr/bin/env bash
# Walkthrough for nmcli-connection. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start nmcli-connection
ssh servera

# Create the connection labdummy on the dummy interface dummy0 with address 10.99.0.10/24
sudo nmcli connection add type dummy ifname dummy0 con-name labdummy ipv4.method manual ipv4.addresses 10.99.0.10/24
nmcli connection show

# Set the DNS server 10.99.0.53 and the search domain lab.example.com
sudo nmcli connection modify labdummy ipv4.dns 10.99.0.53 ipv4.dns-search lab.example.com
nmcli -g ipv4.dns,ipv4.dns-search connection show labdummy

# Add a second address 10.99.0.11/24
sudo nmcli connection modify labdummy +ipv4.addresses 10.99.0.11/24
nmcli -g ipv4.addresses connection show labdummy

# Activate labdummy and check the address on dummy0
sudo nmcli connection up labdummy
ip -4 addr show dummy0

# Turn off automatic start for labdummy
sudo nmcli connection modify labdummy connection.autoconnect no
nmcli -g connection.autoconnect connection show labdummy

# Save the IPv4 settings of the profile in ~/nm-show.txt
nmcli -f ipv4 connection show labdummy > ~/nm-show.txt
cat ~/nm-show.txt

# Grade on workstation
oslab grade nmcli-connection
