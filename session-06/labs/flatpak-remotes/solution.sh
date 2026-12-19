#!/usr/bin/env bash
# Walkthrough for flatpak-remotes. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start flatpak-remotes
ssh servera

# Add the Flathub remote for the whole system
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak remotes

# Add a user remote named flathub-user as student
flatpak remote-add --user --if-not-exists flathub-user https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak remotes --user

# Search for calculator applications and save the result in ~/search.txt
flatpak search --columns=application calculator > ~/search.txt
cat ~/search.txt

# Save the name, URL and options of every remote in ~/remotes.txt
flatpak remotes --columns=name,url,options > ~/remotes.txt
cat ~/remotes.txt

# Disable the system remote flathub
sudo flatpak remote-modify --disable flathub
flatpak remotes --show-disabled

# Delete the user remote flathub-user
flatpak remote-delete --user flathub-user
flatpak remotes --show-disabled

# Grade on workstation
oslab grade flatpak-remotes
