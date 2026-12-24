# RHCE lab setup (lab pack rhce10)

The RHCE labs run on three RHEL VMs on your own computer: **control** (where you work, run Ansible and oslab) and two
managed nodes, **node1** and **node2**. A laptop with 8 GB of RAM can use [one VM](#one-vm-lab-laptops-with-8-gb-of-ram)
instead. Do this once, before the first lab.

## What you need

- VMware Workstation (VMware Fusion on a Mac), VirtualBox or KVM.
- The RHEL 9 or RHEL 10 DVD from a free Red Hat Developer account (https://developers.redhat.com).
- About 50 GB of free disk and 6 GB of free memory for the three VMs (2 GB each; 16 GB in total is comfortable).

## 1. Create the three VMs

Install RHEL on each VM (Minimal Install is enough), with:

| VM | Host name | Address |
|---|---|---|
| control | control.lab.example.com | 172.25.250.20 |
| node1 | node1.lab.example.com | 172.25.250.21 |
| node2 | node2.lab.example.com | 172.25.250.22 |

- A user **student** that is an administrator, with the same password on every VM.
- One network all three VMs share, with internet (a NAT network).
- Register each VM with Red Hat: `sudo subscription-manager register`.

Other addresses? Put yours in `/etc/oslab.env` on control, for example `NODE1_IP=192.168.122.21`.

## 2. Names and sudo

On each VM, as root, let student use sudo without a password (Ansible's `become` uses it):

```
echo 'student ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/student
```

On control, add the three names to `/etc/hosts`:

```
sudo tee -a /etc/hosts <<'HOSTS'
172.25.250.20 control.lab.example.com control
172.25.250.21 node1.lab.example.com node1
172.25.250.22 node2.lab.example.com node2
HOSTS
```

## 3. Install the lab kit on control

As student on control:

```
sudo dnf install -y git
curl -fsSL https://raw.githubusercontent.com/opensprig/oslab-labs/main/install.sh | bash -s -- --pack rhce10
```

It installs the `oslab` command and Ansible (`ansible-core`), creates your SSH key and copies it to node1 and node2
(it asks for student's password once per node).

## 4. Link control to the learning portal, and connect

```
oslab login you@example.com    # the email you sign in to OpenSprig with; open the link it shows
oslab connect                  # runs in the background from now on, also after a reboot
```

## 5. Check the lab

Press **Check my lab** on the Lab setup page, or run `oslab doctor` on control. It checks Ansible on control, the
names, SSH key login, sudo and Python on node1 and node2, and that `ansible all -m ping` reaches both nodes. Fix any
line marked FAIL (each says how), then check again.

## 6. Take a snapshot

Snapshot all three VMs and name it clean-install. If a lab breaks a VM, go back to it.

## One-VM lab (laptops with 8 GB of RAM)

Build only **control**. Install the kit with `--single`; node1 and node2 then become other names for control, so
Ansible manages control itself:

```
curl -fsSL https://raw.githubusercontent.com/opensprig/oslab-labs/main/install.sh | bash -s -- --pack rhce10 --single
```

In `/etc/hosts` on control, give node1 and node2 control's own address (`ip -br a` shows it). Every lab works the
same way.

## Troubleshooting

- **SSH asks for a password:** run `ssh-copy-id student@node1` (and node2) on control.
- **Ansible says "Missing sudo password":** step 2 was not done on that node.
- **`ansible: command not found`:** run `sudo dnf install -y ansible-core` on control.
- Still stuck? Ask in your batch's Questions on the learning portal.
