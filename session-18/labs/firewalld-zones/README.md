# Guided exercise: firewalld-zones

## Outcomes
- Explain zones, services, ports and sources.
- Create a zone with `--new-zone` and make it available with a reload.
- Add services, ports and sources permanently.
- List the zone configuration.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start firewalld-zones
[student@workstation ~]$ ssh servera
```
Setup installed and started `firewalld` and removed an earlier zone `labzone`.

## Instructions
1. **Create the permanent zone labzone and reload**
   A firewalld **zone** is a set of rules for one level of trust. A connection belongs to one zone, chosen by its network interface or by its **source address**. The commands use `--permanent` to store the change on disk. A new permanent zone is not usable until you **reload**.
   Create `labzone` with `sudo firewall-cmd --permanent --new-zone=labzone` and run `sudo firewall-cmd --reload`.
   ```
   [student@servera ~]$ sudo firewall-cmd --permanent --new-zone=labzone
   [student@servera ~]$ sudo firewall-cmd --reload
   [student@servera ~]$ firewall-cmd --get-zones
   ```
2. **Allow the services http and https in labzone permanently**
   A **service** is a named list of ports and protocols. Add two services to `labzone` with `--zone=labzone --add-service=...`, and use `--permanent`. To save typing you can repeat the option twice in the same command.
   A permanent change does not affect the running firewall until the next reload (the last task).
   ```
   [student@servera ~]$ sudo firewall-cmd --permanent --zone=labzone --add-service=http --add-service=https
   [student@servera ~]$ sudo firewall-cmd --permanent --zone=labzone --list-services
   ```
3. **Allow the port 9090/tcp in labzone permanently**
   When no service fits, open a **port** with `--add-port=PORT/PROTOCOL`. Add `9090/tcp` to `labzone` permanently.
   ```
   [student@servera ~]$ sudo firewall-cmd --permanent --zone=labzone --add-port=9090/tcp
   [student@servera ~]$ sudo firewall-cmd --permanent --zone=labzone --list-ports
   ```
4. **Bind the source 10.99.0.0/24 to labzone**
   A **source** assigns traffic from an address range to a zone, whichever interface it arrives on. Add `10.99.0.0/24` to `labzone` permanently with `--add-source`. Traffic from that range then gets the rules of `labzone` instead of those of the default zone.
   ```
   [student@servera ~]$ sudo firewall-cmd --permanent --zone=labzone --add-source=10.99.0.0/24
   [student@servera ~]$ sudo firewall-cmd --permanent --zone=labzone --list-sources
   ```
5. **Reload the firewall and save the zone in ~/labzone.txt**
   `sudo firewall-cmd --reload` loads the permanent configuration into the running firewall. Afterwards `firewall-cmd --zone=labzone --list-all` shows the **running** zone: its services, ports and sources.
   Save that output in `/home/student/labzone.txt` (also written `~/labzone.txt`).
   ```
   [student@servera ~]$ sudo firewall-cmd --reload
   [student@servera ~]$ firewall-cmd --zone=labzone --list-all | tee ~/labzone.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade firewalld-zones
[student@workstation ~]$ oslab finish firewalld-zones
```
