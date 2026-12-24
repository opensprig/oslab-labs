# Guided exercise: dnf-history

## Outcomes
- Find the package that provides a command with `dnf provides`.
- Install several packages and read the DNF transaction history.
- Undo a transaction.
- Install a local RPM file with DNF and list repositories.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start dnf-history
[student@workstation ~]$ ssh servera
```
Setup removed the packages `zip`, `unzip` and `tree` and downloaded the package file `tree` to `~/rpms`. Servera must be registered and able to reach its repositories.

## Instructions
1. **Find the package that provides /usr/sbin/semanage and save its name in ~/semanage-pkg.txt**
   When a command is missing, you need the package that ships it. `dnf provides PATH` searches the repositories (installed or not) for the file.
   Find the package that provides `/usr/sbin/semanage` and save the **package name** in `/home/student/semanage-pkg.txt` (also written `~/semanage-pkg.txt`). Write the name (for example `package-name`), not the whole result.
   ```
   [student@servera ~]$ dnf provides /usr/sbin/semanage
   [student@servera ~]$ echo policycoreutils-python-utils > ~/semanage-pkg.txt
   ```
2. **Install zip and unzip with one dnf command**
   Install the two archive tools `zip` and `unzip` in **one** `dnf install` command, so that DNF records them as a single transaction. Use `sudo` and the `-y` option to answer yes.
   Then confirm with `rpm -q zip unzip`.
   ```
   [student@servera ~]$ sudo dnf -y install zip unzip
   [student@servera ~]$ rpm -q zip unzip
   ```
3. **Find the transaction ID that installed zip and save it in ~/zip-txn.txt**
   DNF keeps a numbered history of every install, update and removal. List it with `sudo dnf history`, find the line for your install of `zip unzip`, and read its ID (the number in the first column).
   Save **only the number** in `/home/student/zip-txn.txt` (also written `~/zip-txn.txt`). You can check your choice with `sudo dnf history info NUMBER`.
   ```
   [student@servera ~]$ sudo dnf history
   [student@servera ~]$ echo NUMBER > ~/zip-txn.txt   # use the real ID from the list instead of NUMBER
   ```
4. **Undo that transaction**
   Because the history knows what the transaction installed, DNF can reverse it: `sudo dnf history undo NUMBER` removes the packages that the transaction added.
   Use the number you saved. Afterwards `zip` and `unzip` must no longer be installed.
   ```
   [student@servera ~]$ sudo dnf -y history undo $(cat ~/zip-txn.txt)
   [student@servera ~]$ rpm -q zip unzip
   ```
5. **Install the tree package from the file in ~/rpms**
   DNF can install a package from a file on disk, and it still resolves any dependencies from the repositories. Give it the path of the `tree` file you find in `~/rpms`.
   Use `sudo dnf -y install` with the file path, then check with `rpm -q tree`.
   ```
   [student@servera ~]$ sudo dnf -y install ~/rpms/tree-*.rpm
   [student@servera ~]$ rpm -q tree
   ```
6. **List all repositories in ~/repos.txt**
   `dnf repolist` shows the enabled repositories. Add `--all` to include the disabled ones as well.
   Save the output of `dnf repolist --all` in `/home/student/repos.txt` (also written `~/repos.txt`). On a registered RHEL system it contains the BaseOS and AppStream repositories.
   ```
   [student@servera ~]$ dnf repolist --all > ~/repos.txt
   [student@servera ~]$ cat ~/repos.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade dnf-history
[student@workstation ~]$ oslab finish dnf-history
```
