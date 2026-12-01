# Investigate and Resolve SELinux Issues

A web site on servera fails to start or serve content because of SELinux. Find the causes, fix the port label, the file labels and a boolean, and keep SELinux in enforcing mode. Start the lab on workstation, complete the tasks, then run the grader on workstation.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start selinux-troubleshooting` |
| Grade | `oslab grade selinux-troubleshooting` |
| Finish | `oslab finish selinux-troubleshooting` |

## Tasks

1. **Start the lab and log in to servera** Setup configures a site that listens on port 8888 from /srv/labsite.
2. **Try to start httpd and read why it fails**
3. **Allow httpd to use TCP port 8888**
4. **Label /srv/labsite and its files httpd_sys_content_t permanently**
5. **Turn on httpd_enable_homedirs permanently**
6. **Start httpd and enable it at boot**
7. **Test the site on port 8888**
8. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
