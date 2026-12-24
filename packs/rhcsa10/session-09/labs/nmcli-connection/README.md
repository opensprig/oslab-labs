# Guided exercise: nmcli-connection

## Outcomes
- Create a connection profile with `nmcli connection add`.
- Change IPv4 settings with `nmcli connection modify`.
- Add a second address and DNS servers.
- Bring a connection up and verify it with `ip`.

**Run on:** `servera`. Use `sudo` for the commands that need root.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start nmcli-connection
[student@workstation ~]$ ssh servera
```
Setup removed any earlier profile named `labdummy`. You will create the new profile for a **dummy** interface, which does not carry traffic and cannot break the connection to servera.

## Instructions
1. **Create the connection labdummy on the dummy interface dummy0 with address 10.99.0.10/24**
   NetworkManager stores each configuration as a **connection profile**. `nmcli connection add` creates one. You need a type (`dummy`), an interface name (`ifname dummy0`), a profile name (`con-name labdummy`), a manual IPv4 method and the address.
   Use `sudo`. The prefix `/24` is the netmask in short form (255.255.255.0).
   ```
   [student@servera ~]$ sudo nmcli connection add type dummy ifname dummy0 con-name labdummy ipv4.method manual ipv4.addresses 10.99.0.10/24
   [student@servera ~]$ nmcli connection show
   ```
2. **Set the DNS server 10.99.0.53 and the search domain lab.example.com**
   Name resolution settings belong to the profile too. Use `nmcli connection modify labdummy` with `ipv4.dns` for the server and `ipv4.dns-search` for the search domain. Modify only changes the saved profile: the running interface is not touched until you bring the connection up again.
   ```
   [student@servera ~]$ sudo nmcli connection modify labdummy ipv4.dns 10.99.0.53 ipv4.dns-search lab.example.com
   [student@servera ~]$ nmcli -g ipv4.dns,ipv4.dns-search connection show labdummy
   ```
3. **Add a second address 10.99.0.11/24**
   A profile can hold several addresses. To **add** one without replacing the first, put a plus sign in front of the property name: `+ipv4.addresses`. Without the plus, the new address would replace the old one.
   ```
   [student@servera ~]$ sudo nmcli connection modify labdummy +ipv4.addresses 10.99.0.11/24
   [student@servera ~]$ nmcli -g ipv4.addresses connection show labdummy
   ```
4. **Activate labdummy and check the address on dummy0**
   Changes in a profile become active when you bring the connection **up**. Run `sudo nmcli connection up labdummy` and look at the interface with `ip -4 addr show dummy0`: both addresses should be listed.
   ```
   [student@servera ~]$ sudo nmcli connection up labdummy
   [student@servera ~]$ ip -4 addr show dummy0
   ```
5. **Turn off automatic start for labdummy**
   By default a profile starts by itself at boot (`connection.autoconnect yes`). This lab profile should not. Set `connection.autoconnect` to `no` and read it back with `nmcli -g connection.autoconnect connection show labdummy`.
   ```
   [student@servera ~]$ sudo nmcli connection modify labdummy connection.autoconnect no
   [student@servera ~]$ nmcli -g connection.autoconnect connection show labdummy
   ```
6. **Save the IPv4 settings of the profile in ~/nm-show.txt**
   Save the output of `nmcli -f ipv4 connection show labdummy` in `/home/student/nm-show.txt` (also written `~/nm-show.txt`). The `-f` option limits the output to one group of properties.
   ```
   [student@servera ~]$ nmcli -f ipv4 connection show labdummy > ~/nm-show.txt
   [student@servera ~]$ cat ~/nm-show.txt
   ```

## Grade and finish
On **workstation**:
```
[student@workstation ~]$ oslab grade nmcli-connection
[student@workstation ~]$ oslab finish nmcli-connection
```
