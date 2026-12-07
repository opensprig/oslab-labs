# Manage Network Security

Publish a web site on a non-standard port on servera: allow the port in SELinux and in the firewall, then test it from workstation. Start the lab on workstation, complete the tasks, then run the grader on workstation.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start firewall-ports` |
| Grade | `oslab grade firewall-ports` |
| Finish | `oslab finish firewall-ports` |

## Tasks

1. **Start the lab and log in to servera** Setup configures a site on port 8082. SELinux and the firewall do not allow it yet.
2. **Try to start httpd and find out why it fails**
3. **Allow httpd to use TCP port 8082 in SELinux**
4. **Start httpd and enable it at boot**
5. **Open TCP port 8082 in the firewall permanently and reload**
6. **From workstation, test the site**
7. **Grade on workstation**

**One-VM lab:** workstation is this same VM, so step 6 runs here. A machine can always reach itself, so the test works
even before the firewall rule is added; the grader checks the rule itself. To see the firewall block a request, run
`curl http://ADDRESS:8082` from another machine (for example your own computer), where ADDRESS is this VM's address
(`ip -br a`), before and after adding the rule.

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.

## Optional console exercise (not graded)
Take a snapshot first, then practise the root password reset with `rd.break` on servera as taught in class. Remember `touch /.autorelabel` before you exit.
