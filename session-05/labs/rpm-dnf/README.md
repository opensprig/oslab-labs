# Install and Update Software with RPM

Query RPM packages, install software with DNF and enable a local repository on servera. Start the lab on workstation, complete the tasks, then run the grader on workstation to check the result. The machine must be registered and have working repositories.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start rpm-dnf` |
| Grade | `oslab grade rpm-dnf` |
| Finish | `oslab finish rpm-dnf` |

## Tasks

1. **Start the lab and log in to servera**
2. **Find which package owns /etc/ssh/sshd_config and save the name in ~/owner.txt**
3. **Create the repository file /etc/yum.repos.d/lab-local.repo** Repository id lab-local, baseurl file:///var/lab-repo, enabled, gpgcheck off.
4. **Confirm that lab-local is listed**
5. **Install tree from the lab-local repository only** Disable all other repositories for this command.
6. **Install lsof from the normal repositories**
7. **Look at the transaction history**
8. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
