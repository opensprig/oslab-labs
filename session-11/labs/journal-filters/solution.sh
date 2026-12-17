#!/usr/bin/env bash
# Walkthrough for journal-filters. Run on servera as student (root commands use sudo).
set -euo pipefail

# Start the lab and log in to servera
oslab start journal-filters
ssh servera

# Save the last 10 messages of sshd.service in ~/sshd.txt
sudo journalctl -u sshd.service -n 10 --no-pager > ~/sshd.txt
cat ~/sshd.txt

# Save only the messages of priority warning and worse from this boot in ~/priority.txt
sudo journalctl -b -p warning --no-pager > ~/priority.txt
grep labfilter ~/priority.txt

# Save the messages of the tag labfilter in ~/tagged.txt
sudo journalctl -t labfilter --no-pager > ~/tagged.txt
cat ~/tagged.txt

# Save the messages of the last 30 minutes in ~/recent.txt
sudo journalctl --since '30 minutes ago' --no-pager > ~/recent.txt
wc -l ~/recent.txt

# Log a message of your own and save it, found by your user ID, in ~/mine.txt
logger 'hello from student'
sudo journalctl _UID=$(id -u) --no-pager | grep 'hello from student' > ~/mine.txt
cat ~/mine.txt

# Grade on workstation
oslab grade journal-filters
