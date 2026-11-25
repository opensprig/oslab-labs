# Session 0 - Build your lab

Build three RHEL 10 virtual machines in VMware Workstation. Do this **before** the first class.

| VM | Address | Role |
|---|---|---|
| workstation | 172.25.250.9 | Your desktop. You run `oslab` here. |
| servera | 172.25.250.10 | Managed server A |
| serverb | 172.25.250.11 | Managed server B |

## What you need
- A PC with at least 8 GB of free RAM and 70 GB of free disk space. 16 GB RAM in total is comfortable.
- VMware Workstation installed.
- The **RHEL 10 DVD ISO** (the full DVD, not the small boot ISO) from your Red Hat Developer account.
- Internet access during installation.

## 1. Create the lab network
In VMware: **Edit > Virtual Network Editor > Change Settings**.
1. Add a network, for example `VMnet2`, type **Host-only**.
2. Subnet IP `172.25.250.0`, mask `255.255.255.0`.
3. **Untick** "Use local DHCP service to distribute IP address to VMs".

## 2. Create each VM
Create the three VMs (workstation, servera, serverb) with these settings:

| Setting | workstation | servera / serverb |
|---|---|---|
| Memory | 3 GB | 2 GB |
| CPUs | 2 | 1 |
| Disk | 20 GB, **SCSI**, single file | 20 GB, **SCSI** |
| Network adapter 1 | NAT | NAT |
| Network adapter 2 | Host-only (`VMnet2`) | Host-only (`VMnet2`) |
| CD/DVD | RHEL 10 DVD ISO | RHEL 10 DVD ISO |

Do not add extra disks yet. We add them in the storage sessions.

## 3. Install with the kickstart file
Boot the VM from the ISO. At the boot menu press **e**, find the line that starts with `linuxefi` or `linux`, and add this at the end (use the file for that VM):

```
inst.ks=https://raw.githubusercontent.com/opensprig/rhcsa10-labs/main/session-00-environment/kickstart/ks-servera.cfg
```
Use `ks-workstation.cfg` for workstation and `ks-serverb.cfg` for serverb. Press **Ctrl+X** to start. The installer runs by itself and reboots. This needs the repository to be public.

If the kickstart does not work, install RHEL 10 manually (minimal install for the servers, Server with GUI for workstation), create the user `student` with administrator rights, and continue at step 4.

## 4. Set the network address
Log in on each VM as `root` (password `redhat`) and run the network script. All three VMs get internet through the NAT adapter, so each can download it:

```
curl -O https://raw.githubusercontent.com/opensprig/rhcsa10-labs/main/session-00-environment/bootstrap/configure-network.sh
bash configure-network.sh workstation     # use servera or serverb on the other VMs
```
If your network devices are not `ens160` (NAT) and `ens192` (host-only), check them with `ip link` and pass the names: `bash configure-network.sh servera <host-only-nic> <nat-nic>`.

On workstation, also clone the labs for the next step (git is installed by the kickstart):
```
su - student
git clone https://github.com/opensprig/rhcsa10-labs
```

## 5. Prepare workstation and verify
Still logged in as `student` on workstation:
```
cd ~/rhcsa10-labs
./session-00-environment/bootstrap/prepare-workstation.sh
./session-00-environment/bootstrap/verify-env.sh
```
Every line should show `PASS`.

## 6. Snapshot
Take a VMware snapshot of all three VMs named `clean-install`. If a lab breaks a machine, you can go back.

## Troubleshooting
- Ask in the community group and include the output of `verify-env.sh`.
- `ip -br a` shows the addresses. servera must show 172.25.250.10 on the host-only adapter.
- Wrong adapter order? Shut down the VM and swap the adapters, or pass the NIC names to `configure-network.sh`.
