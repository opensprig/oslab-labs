# Guided exercise: flatpak-remotes

## Outcomes
- Explain what a Flatpak remote is and the difference between system and user installations.
- Add, list, disable and remove remotes.
- Search a remote for an application.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start flatpak-remotes
[student@workstation ~]$ ssh servera
```
Setup installed `flatpak` and removed every Flatpak remote. Servera needs internet access to download the remote definition and the application list.

## Instructions
1. **Add the Flathub remote for the whole system**
   A Flatpak **remote** is an online source of applications, like a DNF repository. A **system** installation is shared by all users and needs `sudo`; a **user** installation belongs to one user and does not.
   Add the remote named `flathub` from `https://dl.flathub.org/repo/flathub.flatpakrepo` for the whole system. Use `--if-not-exists` so the command is safe to repeat.
   ```
   [student@servera ~]$ sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
   [student@servera ~]$ flatpak remotes
   ```
2. **Add a user remote named flathub-user as student**
   Now add a second remote, but only for your own account. Run `flatpak remote-add` **without** `sudo` and with the option `--user`, and name it `flathub-user` (same URL).
   Because it is a user installation, it is stored under your home directory and other users do not see it. Check with `flatpak remotes --user`.
   ```
   [student@servera ~]$ flatpak remote-add --user --if-not-exists flathub-user https://dl.flathub.org/repo/flathub.flatpakrepo
   [student@servera ~]$ flatpak remotes --user
   ```
3. **Search for calculator applications and save the result in ~/search.txt**
   Searching a remote reads its list of applications. Run `flatpak search calculator`, and save the output with `--columns=application` (only the application IDs) in `/home/student/search.txt` (also written `~/search.txt`).
   The IDs look like `org.example.App`. The list should include an entry with `Calculator` in its name.
   ```
   [student@servera ~]$ flatpak search --columns=application calculator > ~/search.txt
   [student@servera ~]$ cat ~/search.txt
   ```
4. **Save the name, URL and options of every remote in ~/remotes.txt**
   Do this before step 6, while both remotes still exist. `flatpak remotes` can show more columns. Use `--columns=name,url,options` and save the output in `/home/student/remotes.txt` (also written `~/remotes.txt`). The `options` column tells you whether a remote is `system` or `user` and whether it is `disabled`.
   ```
   [student@servera ~]$ flatpak remotes --columns=name,url,options > ~/remotes.txt
   [student@servera ~]$ cat ~/remotes.txt
   ```
5. **Disable the system remote flathub**
   Disabling a remote keeps its settings but stops Flatpak from using it. Use `sudo flatpak remote-modify` with `--disable` for the remote `flathub`.
   Then run `flatpak remotes --show-disabled`: disabled remotes are hidden from the normal list, and the options column of `flathub` should include `disabled`.
   ```
   [student@servera ~]$ sudo flatpak remote-modify --disable flathub
   [student@servera ~]$ flatpak remotes --show-disabled
   ```
6. **Delete the user remote flathub-user**
   Remove the remote you added for your own account. Run `flatpak remote-delete` as `student` without `sudo`, with `--user`.
   After this only the (disabled) system remote remains.
   ```
   [student@servera ~]$ flatpak remote-delete --user flathub-user
   [student@servera ~]$ flatpak remotes --show-disabled
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade flatpak-remotes
[student@workstation ~]$ oslab finish flatpak-remotes
```
