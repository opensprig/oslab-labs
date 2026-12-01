# Control SELinux File Contexts

Check the SELinux mode, record file labels and give a new directory the correct default label on servera. Start the lab on workstation, complete the tasks, then run the grader on workstation.

| | |
|---|---|
| Run on | servera |
| Start | `oslab start selinux-contexts` |
| Grade | `oslab grade selinux-contexts` |
| Finish | `oslab finish selinux-contexts` |

## Tasks

1. **Start the lab and log in to servera** Setup creates /web/index.html with the default label.
2. **Show the current SELinux mode and the mode set in the config file**
3. **Look at the label of /web/index.html**
4. **Add a default rule so /web and everything below it is labeled httpd_sys_content_t**
5. **Apply the rule to the existing files**
6. **Save the new label of /web/index.html in ~/context.txt**
7. **Grade on workstation**

The full guide with hints and solutions is in the OpenSprig learning portal. Reference commands are in `solution.sh`.
