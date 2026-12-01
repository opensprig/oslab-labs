# Lab: register-system (graded)

## Outcomes
- Register workstation, servera and serverb with your free Red Hat Developer account.
- Confirm that each VM can use the Red Hat software repositories.

You need the Red Hat Developer account from the pre-class checklist. Never share your password in the community groups.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start register-system
Lab register-system is ready. Register all three VMs.
```
This only checks that servera and serverb are reachable and have internet access. If it stops with a message, fix that first (see Troubleshooting).

## Instructions
Do steps 1 to 3 on **workstation**, then repeat them on **servera** and **serverb** (`ssh servera`, `ssh serverb`; type `exit` to return).

1. Register the system. Enter your Red Hat username and password when asked.
   ```
   [student@workstation ~]$ sudo subscription-manager register
   Registering to: subscription.rhsm.redhat.com:443
   Username: <your-red-hat-username>
   Password:
   The system has been registered with ID: 3b1c...
   The registered system name is: workstation.lab.example.com
   ```
   If the system says it is already registered, you are done with this step. Do not use `--force`.

2. Check the subscription status.
   ```
   [student@workstation ~]$ sudo subscription-manager status
   Overall Status: Disabled        <- normal with Simple Content Access
   Content Access Mode is set to Simple Content Access...
   ```
   `Disabled`, `Current` or a note about Simple Content Access are all fine. What matters is step 3.

3. List the repositories.
   ```
   [student@workstation ~]$ dnf repolist
   repo id                         repo name
   rhel-8-for-x86_64-appstream-rpms  Red Hat Enterprise Linux 8 for x86_64 - AppStream (RPMs)
   rhel-8-for-x86_64-baseos-rpms     Red Hat Enterprise Linux 8 for x86_64 - BaseOS (RPMs)
   ```
   You must see a BaseOS and an AppStream repository for your RHEL version.

## Verify your work (before grading)
On **each** of the three VMs this must be true:

| Check | Command | Good result |
|---|---|---|
| The VM has an identity | `sudo subscription-manager identity` | prints a `system identity:` UUID and the name; no error |
| Repositories are visible | `dnf repolist` | at least BaseOS and AppStream are listed |

If `identity` says `This system is not yet registered`, go back to step 1 on that VM.

## Grade
On workstation: `oslab grade register-system`. Expected: `Result: 6 of 6 checks passed.`

## Finish
`oslab finish register-system` does not unregister your systems. You need the registration in later sessions.

## Troubleshooting
| Message | Cause and fix |
|---|---|
| `Invalid username or password` | Log in at https://access.redhat.com to confirm your account. Use your login name, not your email, if needed. |
| `Unable to reach the server` | The VM has no internet. Check with `curl -I https://access.redhat.com` and the NAT adapter. |
| `repolist` is empty | Registration did not finish. Run `sudo subscription-manager register` again, then `sudo dnf clean all`. |
