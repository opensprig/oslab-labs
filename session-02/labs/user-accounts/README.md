# Guided exercise: user-accounts

**Goal:** manage local user accounts with `useradd`, `usermod` and `userdel`, and read the result in `/etc/passwd`.

**Run on:** `servera` (log in from workstation with `ssh student@servera`). Use `sudo` for the commands.

## Prepare
On workstation: `oslab start user-accounts`

Setup creates two users on servera: `tom` and `temp1`.

## Tasks
1. Create the user `maria` with UID `3001`, the comment (full name) `Maria Lopez`, and the shell `/bin/bash`. Check it with `id maria` and `grep maria /etc/passwd`.
2. Create a system account `svc-backup` that cannot log in: use `useradd -r` and the shell `/sbin/nologin`. Which UID range does it get? Compare with `/etc/login.defs`.
3. Change the user `tom`: set the comment to `Tom Baker` and the shell to `/bin/sh`.
4. Lock the account of `tom` with `usermod -L`. Check with `passwd -S tom` (status `LK`).
5. Delete the user `temp1` together with the home directory (`userdel -r`).
6. Look at the fields of the `maria` line in `/etc/passwd`. Write down what each of the seven fields means.

## Check and clean up
`oslab grade user-accounts` checks your result. Compare with `solution.sh` if you get stuck.
When you are done: `oslab finish user-accounts`
