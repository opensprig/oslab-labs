# Lab: register-system (graded)

**Goal:** register all three lab VMs with your free Red Hat Developer account so they can use Red Hat software repositories.

**Run on:** `workstation`, `servera` and `serverb`.

You need the Red Hat Developer account from the pre-class checklist. Never share your password in the community groups.

## Prepare
On workstation: `oslab start register-system`
This only checks that the three VMs are reachable and have internet access.

## Tasks
On each VM (workstation, servera, serverb):
1. Register the system with `sudo subscription-manager register`. Enter your Red Hat username and password when asked.
2. Attach the system to your Developer subscription if the tool tells you to, and check the result with `sudo subscription-manager status`.
3. Confirm that the Red Hat repositories are visible with `dnf repolist`.

## Grade
On workstation: `oslab grade register-system`
The grade checks that each VM shows a valid system identity and that at least one repository is enabled.

## Clean up
`oslab finish register-system` does not unregister your systems. You need the registration in the next sessions.
