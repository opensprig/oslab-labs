# Guided exercise: firewalld-rich-rules

## Outcomes
- Add ports and services to the default zone permanently.
- Write a rich rule with a source address and an action.
- Explain runtime and permanent configuration and `--reload`.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start firewalld-rich-rules
[student@workstation ~]$ ssh servera
```
Setup installed and started `firewalld` and removed the rules from earlier runs. The rules in this lab do not block SSH.

## Instructions
1. **Open 8443/tcp permanently in the default zone**
   Find the default zone with `firewall-cmd --get-default-zone` (normally `public`). Without `--zone`, `firewall-cmd` uses it. Open the port `8443/tcp` with `--permanent`.
   A permanent rule is stored but **not active** until you reload; you do that in the last task.
   ```
   [student@servera ~]$ firewall-cmd --get-default-zone
   [student@servera ~]$ sudo firewall-cmd --permanent --add-port=8443/tcp
   [student@servera ~]$ sudo firewall-cmd --permanent --list-ports
   ```
2. **Allow the service https permanently in the default zone**
   Add the predefined service `https` (TCP 443) with `--permanent --add-service=https`. The list of known services comes from `firewall-cmd --get-services`.
   ```
   [student@servera ~]$ sudo firewall-cmd --permanent --add-service=https
   [student@servera ~]$ sudo firewall-cmd --permanent --list-services
   ```
3. **Reject http from 192.0.2.0/24 with a rich rule**
   A **rich rule** can match a source, a service or port, and an action (`accept`, `reject` or `drop`). `reject` sends an error back to the client, and `drop` ignores the packet silently. Add this rule permanently (keep the quotes as shown):
   `rule family="ipv4" source address="192.0.2.0/24" service name="http" reject`
   Use `--add-rich-rule='...'` and list it with `--list-rich-rules`.
   ```
   [student@servera ~]$ sudo firewall-cmd --permanent --add-rich-rule='rule family="ipv4" source address="192.0.2.0/24" service name="http" reject'
   [student@servera ~]$ sudo firewall-cmd --permanent --list-rich-rules
   ```
4. **Open 7777/tcp for the running firewall only, then reload**
   Without `--permanent` a rule changes only the **running** firewall and is gone after a reload or reboot. Open `7777/tcp` that way and check it with `firewall-cmd --list-ports`.
   Then run `sudo firewall-cmd --reload`: the runtime rule disappears and the permanent ones (8443/tcp, https and the rich rule) become active.
   ```
   [student@servera ~]$ sudo firewall-cmd --add-port=7777/tcp
   [student@servera ~]$ firewall-cmd --list-ports
   [student@servera ~]$ sudo firewall-cmd --reload
   [student@servera ~]$ firewall-cmd --list-ports
   ```
5. **Save the active rules of the default zone in ~/fw-list.txt**
   Save the output of `firewall-cmd --list-all` (the running configuration of the default zone) in `/home/student/fw-list.txt` (also written `~/fw-list.txt`). It shows the interfaces, services, ports and rich rules together.
   ```
   [student@servera ~]$ firewall-cmd --list-all > ~/fw-list.txt
   [student@servera ~]$ cat ~/fw-list.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade firewalld-rich-rules
[student@workstation ~]$ oslab finish firewalld-rich-rules
```
