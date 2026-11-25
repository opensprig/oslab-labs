# Guided exercise: superuser-access

**Goal:** see the difference between `su` and `sudo`, give a user full sudo rights through the `wheel` group, and give another user one single allowed command through a `/etc/sudoers.d` file.

**Run on:** `servera` (log in from workstation with `ssh student@servera`).

## Prepare
On workstation: `oslab start superuser-access`

Setup creates two users on servera, `devuser` and `opsuser`, with the password `redhat123`. Neither can use sudo yet.

## Tasks
1. As `student`, run `id` and `sudo -l`. Which groups are you in, and why can you use sudo?
2. Switch to the root account with `su -` (root password: `redhat`). Run `whoami`, then `exit`.
3. Run `sudo whoami`, then `sudo -u devuser whoami`. What is the difference?
4. Log in as `devuser` with `su - devuser` and run `sudo whoami`. It must fail. Type `exit`.
5. Give `devuser` full administrative rights by adding the user to the `wheel` group with `usermod -aG`. Do not remove other groups.
6. Check again as `devuser`: `sudo whoami` now prints `root` (use the password `redhat123`).
7. Allow `opsuser` to run only `systemctl status sshd` as root with sudo, and nothing else.
   - Create the file `/etc/sudoers.d/opsuser`. Always edit with `sudo visudo -f /etc/sudoers.d/opsuser`.
   - The line you need: `opsuser ALL=(root) /usr/bin/systemctl status sshd`
8. Test as `opsuser`: `sudo systemctl status sshd` works, `sudo systemctl restart sshd` is refused.

## Check and clean up
`oslab grade superuser-access` checks your result. Compare with `solution.sh` if you get stuck.
When you are done: `oslab finish superuser-access`

## Think about it
- Why is `visudo` safer than editing a sudoers file with a normal editor?
- Why do administrators prefer `sudo` over sharing the root password?
