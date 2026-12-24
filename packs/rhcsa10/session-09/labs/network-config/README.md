# Manage Network Configuration

Configure a practice network connection with nmcli on servera, add addresses and DNS settings and create a local name entry. The lab uses a separate dummy interface so your normal connection is never changed. Start the lab on workstation, complete the tasks, then run the grader on workstation.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start network-config` |
| Grade | `oslab grade network-config` |
| Finish | `oslab finish network-config` |

## Tasks

1. **Start the lab and log in to servera**
2. **List your devices, connections and addresses**
3. **Create the connection labnet on a dummy interface dummy1 with the address 10.99.0.1/24**
4. **Add the second address 10.99.0.2/24 to labnet**
5. **Set the DNS server 10.99.0.53 and search domain lab.example.com on labnet**
6. **Bring labnet up and check the addresses**
7. **Add the name app.lab.example.com (alias app) for 10.99.0.10 to /etc/hosts**
8. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
