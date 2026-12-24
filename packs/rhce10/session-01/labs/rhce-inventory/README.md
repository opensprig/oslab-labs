# Build an Ansible project: config, inventory and groups

Work as student on control. Create the project folder ~/ansible with:

1. **ansible.cfg** that uses `./inventory` as its inventory, connects as `student` and uses privilege escalation
   (`become`) with sudo, without asking for a password.
2. **inventory** with the group `dev` (node1), the group `prod` (node2) and the group `webservers`, made of the
   groups `dev` and `prod`.
3. Check it: from ~/ansible, `ansible all -m ping` answers `pong` from node1 and node2, and
   `ansible webservers --list-hosts` lists both.

Start with `oslab start rhce-inventory` (or Start lab on the lab page) and check with `oslab grade rhce-inventory`.
