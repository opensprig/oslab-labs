#!/usr/bin/env bash
# Walkthrough for register-system. Run on EACH VM as student.
sudo subscription-manager register      # asks for your Red Hat username and password
sudo subscription-manager status        # should report a current status
dnf repolist                            # the BaseOS and AppStream repositories should be listed
